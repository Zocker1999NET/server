{
  pkgs,
  ...
}:
let
  # need to be updated when upstream model change
  codingModelName = "Alias: Medium Model (Local) (customendpoint)";
  utilityModelId = "customendpoint/alias.simple-local";
in
{

  # _class = "homeManager.vscodeProfile";

  imports = [
    ./approvedEdits.nix
    ./approvedUrls.nix
  ];

  # mcpServers also configured in specific modules
  mcpServers = {
    ms-learn = {
      type = "http";
      url = "https://learn.microsoft.com/api/mcp";
    };
    # TODO make dependent on osConfig trilium enabled
    trilium-notes = {
      type = "http";
      url = "http://127.0.0.1:37840/mcp";
    };
  };

  userSettings = {

    "chat.byokUtilityModelDefault" = "mainAgent";
    "chat.disableAIFeatures" = false;
    "chat.mcp.discovery.enabled" = {
      # s.t. legacy Local harness can still use MCP servers; and nothing else
      copilot = true;
    };
    "chat.planAgent.defaultModel" = codingModelName;
    "chat.pluginLocations" = {
      # by design not vendored with NixOS config, for live dev-ing
      "~/projects/agent-skills" = true;
    };
    "chat.tools.terminal.blockDetectedFileWrites" = "outsideWorkspace";
    "chat.utilityModel" = utilityModelId;
    "chat.utilitySmallModel" = utilityModelId;
    "chat.viewSessions.orientation" = "stacked";

    "inlineChat.askInChat" = false;
    "inlineChat.defaultModel" = codingModelName;

  };

}
