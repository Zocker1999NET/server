{
  config,
  lib,
  pkgs,
  ...
}:
let
  name = "sshHostKeyCheck";
  missingKeyMessage = escapeShellArg "found no SSH host public key matching the key defined in this NixOS config";

  cfg = config.x-banananetwork.${name};
  sshCfg = config.services.openssh;
  hostname = config.networking.fqdnOrHostName;

  inherit (builtins) any;
  inherit (lib.lists) singleton;
  inherit (lib.meta) getExe;
  inherit (lib.modules) mkIf mkMerge;
  inherit (lib.options) mkEnableOption;
  inherit (lib.strings) escapeShellArg escapeShellArgs;
  inherit (lib.trivial) pipe;
  inherit (pkgs) writeShellApplication writeText;

  mkReportOption =
    desc:
    mkEnableOption ''
      reporting SSH host key comparison failures ${desc}
    ''
    // {
      default = true;
    };

  expectedHostKey = writeText "ssh_host_key_${hostname}.pub" config.x-banananetwork.sshHostPublicKey;
  usedHostKeyFiles = pipe config [
    (c: c.services.openssh.hostKeys)
    (map (k: "${k.path}.pub"))
    escapeShellArgs
  ];
  comparisonScript = writeShellApplication {
    inherit name;
    text = ''
      echo "search for host key as expected by config: ${expectedHostKey}"
      read -r expectedType expectedKey _ < ${expectedHostKey} || true
      # single host key is possible, loop still valid
      # shellcheck disable=SC2043
      for f in ${usedHostKeyFiles}; do
        if [[ ! -f $f ]]; then
          # warn, but ignore error as long as a matching key is found
          echo "file not found: $f" >&2
          continue
        fi
        # ignore comment, only type & key material must match
        read -r keyType key _ < "$f" || true
        if [[ "''${keyType:-}" == "$expectedType" && "''${key:-}" == "$expectedKey" ]]; then
          echo "same host public key found in: $f"
          exit 0
        fi
      done
      echo ${missingKeyMessage}
      exit 1
    '';
  };
in
{

  options.x-banananetwork.${name} = {
    enable = mkEnableOption ''
      comparing the installed SSH host keys with the one defined in the NixOS config.

      If the one defined in the config is not installed locally,
      that will be reported as defined by the other options.

      This mechanic is limited to only scanning for SSH host keys
      configured in {option}`services.openssh.hostKeys`.
    ''; # <- no dot because mkEnableOption
    reportOnSwitch = mkReportOption "with a warning logged when switching the configuration";
    reportToGetty = mkReportOption "with a warning shown by getty";
    reportToJournal = mkReportOption "with a log message to systemd journal";
  };

  config = mkMerge [
    # the implementation must be declared unconditionally so that
    # `services.dynamicIssue.modules.${name}` exists as an option
    {
      services.dynamicIssue.implementations.${name} = {
        description = "a warning if the SSH host key specified in the config is not used by this system";
        after = singleton "sshd-keygen.service";
        runtimeInputs = with pkgs; [
          coreutils
        ];
        script = ''
          err_file=$(mktemp)
          trap 'rm -f "$err_file"' EXIT
          ${getExe comparisonScript} >/dev/null 2>"$err_file" || {
            rc=$?
            cat "$err_file"
            if [[ $rc -eq 1 ]]; then
              echo "[${name}]" ${missingKeyMessage}
            else
              exit $rc  # pass exit code further
            fi
          }
          echo ""  # separation for better visibility
        '';
      };
    }

    (mkIf cfg.enable {

      assertions = [
        {
          assertion = any (x: x) [
            cfg.reportOnSwitch
            cfg.reportToGetty
            cfg.reportToJournal
          ];
          message = "x-banananetwork.${name} enabled but all reporting functions are disabled, rendering the module useless";
        }
        {
          assertion = config.x-banananetwork.sshHostPublicKey != null;
          message = "x-banananetwork.${name} enabled but no SSH host public key is defined in config.x-banananetwork.sshHostPublicKey";
        }
      ];

      warnings = singleton (
        mkIf (!sshCfg.enable)
          "x-banananetwork.${name} probably cannot find any SSH host public keys when services.openssh is disabled"
      );

      # ---

      services.dynamicIssue.modules.${name}.enable = cfg.reportToGetty;

      system.activationScripts.${name} = mkIf cfg.reportOnSwitch {
        supportsDryActivation = true;
        text = ''
          # do never fail activation as it is not fatal
          ${getExe comparisonScript} >/dev/null || {
            rc=$?
            if [[ $rc -eq 1 ]]; then
              echo ""  # separation for better visibility & (hopefully) the script logged nothing
              echo "[${name}]" ${missingKeyMessage}
            else
              # no separation because (hopefully) the script logged something as well
              echo "[${name}] ERROR, exit code: $rc"
            fi
          }
        '';
      };

      systemd.services = mkIf cfg.reportToJournal {
        ${name} = {
          description = "Compares the installed SSH host keys with the one defined in the NixOS config.";
          after = singleton "sshd-keygen.service";
          serviceConfig = {
            DynamicUser = true;
            ExecStart = getExe comparisonScript;
            PrivateDevices = true;
            ProtectControlGroups = true;
            ProtectHome = true;
            ProtectKernelModules = true;
            ProtectKernelTunables = true;
            SystemCallFilter = "@system-service";
            SystemCallErrorNumber = "EPERM";
            Type = "oneshot";
          };
          wantedBy = singleton "multi-user.target";
        };
      };
    })

  ];

}
