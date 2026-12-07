# home-manager module for organize (file management automation tool)
# package: `organize` (see nix/packages/organize)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) types;
  inherit (lib.meta) getExe;
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption mkOption;

  cfg = config.programs.organize;
  settingsFormat = pkgs.formats.yaml { };

  # 2-derivation variant for parse check s.t. errors can reference the generated config file path
  configFileUnchecked = settingsFormat.generate "organize-config.yaml" cfg.settings;
  configFile =
    if cfg.checkConfig then
      pkgs.runCommand "organize-config-checked.yaml" { } ''
        # organize unconditionally creates a log file at startup
        # sandbox has no writable user state dir -> point it at the build dir
        export XDG_STATE_HOME="$PWD/.state"
        ${getExe pkgs.organize} check "${configFileUnchecked}"
        ln -s "${configFileUnchecked}" $out
      ''
    else
      configFileUnchecked;
in
{

  _class = "homeManager";

  options.programs.organize = {

    enable = mkEnableOption "the organize file management automation tool";

    checkConfig = mkOption {
      description = ''
        Whether to check the generated settings
        against {command}`organize check` at build time.
      '';
      type = types.bool;
      default = true;
    };

    settings = mkOption {
      description = ''
        Arbitrary settings for organize.

        Written to {file}`$XDG_CONFIG_HOME/organize/config.yaml`.

        See the [configuration reference](https://organize.readthedocs.io/en/latest/configuration/) for the config structure.
      '';
      type = settingsFormat.type;
      default = { };
    };

  };

  config = mkIf cfg.enable {

    home.packages = [ pkgs.organize ];

    xdg.configFile."organize/config.yaml".source = configFile;

  };

}
