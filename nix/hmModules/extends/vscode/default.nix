{
  config,
  lib,
  libBNet,
  osConfig,
  pkgs,
  ...
}:
let
  inherit (builtins) concatMap;
  inherit (lib.attrsets) attrValues genAttrs mergeAttrsList;
  inherit (lib.lists) any;
  inherit (lib.modules) mkDefault mkIf;
  inherit (lib.options) mkOption;
  inherit (lib.types) attrsOf submodule;

  # quasi-copied from https://github.com/nix-community/home-manager/blob/8355f0a16b2dbb06a97959a918af5b239bbe05ae/modules/programs/vscode/default.nix#L11-L17
  forkModules = [
    "vscode" # do not forget the original!
    "vscodium"
    "cursor"
    "windsurf"
    "kiro"
    "antigravity"
  ];

  mergedMcpServers = mergeAttrsList (
    concatMap (
      fork: map (profile: profile.mcpServers) (attrValues config.programs.${fork}.profiles)
    ) forkModules
  );
in
{
  _class = "homeManager";
  # extend all forks simultaneously
  options.programs = genAttrs forkModules (_: {

    profiles = mkOption {
      type = attrsOf (submodule {
        imports = [
          ./keybindingsByKey.nix
          ./mcpServers.nix
        ];
        config._module.args = {
          inherit libBNet osConfig pkgs;
          hmConfig = config;
        };
      });
    };

  });

  # Native Copilot SDK MCP config, shared by all VS Code profiles and Copilot CLI.
  config = mkIf (any (fork: config.programs.${fork}.enable) forkModules && mergedMcpServers != { }) {
    programs.github-copilot-cli = {
      enable = true;
      package = mkDefault null;
      mcpServers = mergedMcpServers;
    };
  };

}
