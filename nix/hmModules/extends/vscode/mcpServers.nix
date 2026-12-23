# programs.vscode.profiles submodule
{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.options) mkOption;
  inherit (lib.types) attrsOf;
  jsonFormat = pkgs.formats.json { };
in
{
  options.mcpServers = mkOption {
    description = ''
      MCP servers configured for this VS Code profile, using the same entry
      shape as {option}`programs.vscode.profiles.<name>.userMcp.servers`
      (`type`, `url`, `headers`, `command`, `args`, ...).

      Setting is given per-profile to keep the profile definitions
      with their reasoning self-contained.

      Gets translated for the Copilot SDK harness
      which can only apply them globally for all VS Code profiles
      via {option}`programs.github-copilot-cli.mcpServers`.
    '';
    type = attrsOf jsonFormat.type;
    default = { };
    example = {
      github = {
        type = "http";
        url = "https://api.githubcopilot.com/mcp/";
      };
    };
  };
}
