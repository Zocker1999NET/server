{ ... }@flakeArg:
{ pkgs, ... }@systemArg:
# TODO remove once https://github.com/ollama/ollama/pull/20939 is released
final: prev: {
  ollama = prev.ollama.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      (pkgs.fetchpatch {
        url = "https://github.com/ollama/ollama/pull/20939.diff";
        hash = "sha256-JcB+bKgS021w8tAeQ2NKhHgHDjrLSD91qGYEbDREbVE=";
      })
    ];
  });
}
