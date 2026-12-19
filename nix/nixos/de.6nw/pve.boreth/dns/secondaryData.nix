# arg-less Nix file as database
let
  inherit (builtins)
    attrNames
    attrValues
    catAttrs
    concatLists
    foldl'
    mapAttrs
    ;

  mkProvider = ipMap: {
    hostnames = attrNames ipMap;
    inherit ipMap;
    ips = concatLists (attrValues ipMap);
  };
in
rec {

  all =
    let
      list = attrValues providers;
      concatCatAttrs = attr: xs: concatLists (catAttrs attr xs);
    in
    {
      hostnames = concatCatAttrs "hostnames" list;
      ipMap = foldl' (acc: provider: acc // provider.ipMap) { } list;
      ips = concatCatAttrs "ips" list;
    };

  providers = mapAttrs (_: mkProvider) {

    # addresses from https://docs.hetzner.com/networking/dns/overview#authoritative-name-servers
    hetzner = {
      "ns1.first-ns.de." = [
        "213.239.242.238"
        "2a01:4f8:0:a101::a:1"
      ];
      "robotns2.second-ns.de." = [
        "213.133.100.103"
        "2a01:4f8:0:1::5ddc:2"
      ];
      "robotns3.second-ns.com." = [
        "193.47.99.3"
        "2001:67c:192c::add:a3"
      ];
    };

  };

}
