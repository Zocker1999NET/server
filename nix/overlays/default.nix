{
  importWithFlake,
  withSystem,
  ...
}@flakeArg:
let
  inherit (builtins) foldl';
  # TODO upstream
  # https://github.com/NixOS/nixpkgs/issues/516604
  chainOverlays =
    overlays: final: prev:
    foldl' (acc: elem: acc // elem final acc) prev overlays;
  wrapOverlay =
    overlay: final: prev:
    (withSystem prev.stdenv.hostPlatform.system overlay) final prev;
  importOverlay = path: wrapOverlay (importWithFlake path);
in
# dev note: test-build overlayed packages via an appropriate NixOS config's pkgs,
# i.e.: `.#nixosConfigurations.<host>.pkgs.<package>`
{
  _class = "flake";
  flake.overlays = rec {

    # combines overlays that I assign by default to every of NixOS configuration of mine
    #   (does not include overlays from flake inputs)
    #   see nix/nixosModules/default.nix
    default = chainOverlays [
      backports
      bibletime-customs
      fromFlake
      taskwarrior3-customs
      upgrades
    ];

    backports = chainOverlays [
      (importOverlay ./backports.nix)
      (importOverlay ./backport-scopes-manually.nix)
    ];

    bibletime-customs = importOverlay ./bibletime-customs;

    customisations = importOverlay ./customisations.nix;

    # pkgs from external flakes (& restricted packages)
    flakeInputs = importOverlay ./flakeInputs.nix;

    # pkgs from this flake
    fromFlake = importOverlay ./fromFlake.nix;

    systemd-radv-fadeout = importOverlay ./systemd-radv-fadeout;

    taskwarrior3-customs = importOverlay ./taskwarrior3-customs;

    upgrades = importOverlay ./upgrades.nix;

  };
}
