# backports nixos modules from unstable
{ inputs, ... }@flakeArg:
{
  config,
  lib,
  modulesPath,
  ...
}:
let
  inherit (lib.trivial) release;
  nix_stable = "${modulesPath}";
  nix_unstable = "${inputs.nixpkgs_unstable}/nixos/modules";
  backport =
    { path, until }:
    if lib.versionAtLeast release until then
      {
        config.warnings = [ "backporting module ${path} is no longer required on NixOS ${release}" ];
      }
    else
      {
        disabledModules = lib.singleton "${nix_stable}/${path}";
        imports = lib.singleton "${nix_unstable}/${path}";
      };
in
{

  _class = "nixos";

  imports = map backport [
  ];

}
