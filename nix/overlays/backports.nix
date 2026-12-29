{ inputs, libBNet, ... }@flakeArg:
{ ... }@systemArg:
let
  infinite = "999.99";
in
libBNet.backport.backportingConfigOverlay inputs.nixpkgs_unstable {
  # immich-ml unbuildable in 26.11 until openexr build deps are fixed
  # https://github.com/NixOS/nixpkgs/issues/599382
  immich = "27.05";
  # unofficial client of proprietary online service, requires upgrades between NixOS releases
  # e.g. because of https://github.com/hrkfdn/ncspot/issues/1896
  ncspot = infinite;
  # llama.cpp pin in 26.11 lacks bienenelfe1 support, requires 0.40.26 (llama.cpp b13665), see https://github.com/ggml-org/llama.cpp/pull/34301
  ollama = "27.05";
  # gain Git backend support early, see https://github.com/GothenburgBitFactory/taskwarrior/pull/4111
  taskwarrior3 = "26.11";
  # because of https://github.com/NixOS/nixpkgs/issues/546491, increases DB version, so cannot remove backport until 26.11 is released
  trilium-desktop = "26.11";
  # backport all VSCode stuff as dev tools to prevent issues with online services
  vscode = infinite;
  vscode-fhs = infinite;
  vscodium = infinite;
  vscodium-fhs = infinite;
  vscode-extensions = infinite;
  # always required to be backported, hopefully always compatible
  yt-dlp = infinite;
  # should always be compatible & improve experience
  retroarch-joypad-autoconfig = infinite;
}
