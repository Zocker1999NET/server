{ ... }@flakeArg:
{ ... }@systemArg:
# temporary, only required until https://github.com/NixOS/nixpkgs/issues/601897 is fixed
final: prev: {
  bibletime = prev.bibletime.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./patch.patch ];
  });
}
