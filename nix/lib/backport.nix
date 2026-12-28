{ inputs, ... }@flakeArg:
let
  inherit (inputs) nixpkgs nixpkgs_unstable;
  inherit (nixpkgs) lib; # prevent infinite recursion
  inherit (builtins)
    getAttr
    hasAttr
    mapAttrs
    isString
    ;
  inherit (lib.attrsets) attrByPath hasAttrByPath updateManyAttrsByPath;
  inherit (lib.options) showOption;
  inherit (lib.strings) splitString;
  inherit (lib.trivial)
    flip
    pipe
    warn
    warnIf
    ;
in
{
  _class = "flake";
  flake.lib.backport = rec {

    backportByPath =
      let
        pathInterpret = p: if isString p then splitString "." p else p;
      in
      new: orig: prefix:
      flip pipe [
        (map (
          path:
          let
            pathList = pathInterpret path;
            pathFull = pathInterpret prefix ++ pathList;
            error = abort "attr not found on path ${showOption pathFull}";
            newVal = attrByPath pathFull error new;
            origVal = attrByPath pathFull newVal orig;
          in
          {
            path = pathList;
            update =
              _:
              warnIf (hasAttrByPath pathFull orig)
                "backporting attribute ${showOption pathFull} no longer required"
                origVal;
          }
        ))
        (flip updateManyAttrsByPath { })
      ];

    backportNixpkg = backportByPath nixpkgs_unstable nixpkgs;

    backportingOverlay =
      backportPkgs: packageVersionMap: final: prev:
      let
        inherit (prev.lib.trivial) release;
        backportOne =
          name: until:
          let
            alreadyStable = hasAttr name prev && lib.versionAtLeast release until;
            stableSource = warn "consider removing ${name} from backports list as it is now available since ${until}" prev;
            source = if alreadyStable then stableSource else backportPkgs;
            pkg = getAttr name source;
          in
          pkg;
      in
      mapAttrs backportOne packageVersionMap;

    # reinitializes given nixpkgs input with the config of the original nixpkgs input
    # to easily preserve custom user configurations
    backportingConfigOverlay =
      nixpkgsInput: packageVersionMap: final: prev:
      let
        backportPkgs = import nixpkgsInput {
          inherit (prev) config;
          inherit (prev.stdenv.hostPlatform) system;
        };
      in
      backportingOverlay backportPkgs packageVersionMap final prev;

  };
}
