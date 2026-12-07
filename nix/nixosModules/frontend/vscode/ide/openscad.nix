{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.meta) getExe;
in
{

  # _class = "homeManager.vscodeProfile";

  extensions = with pkgs.vscode-extensions; [
    antyos.openscad
  ];

  userSettings = {
    "openscad.launchPath" = getExe pkgs.openscad-unstable;
  };

}
