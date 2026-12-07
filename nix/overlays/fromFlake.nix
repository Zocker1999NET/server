{ ... }@flakeArg:
{ self', ... }@systemArg:
final: prev: {
  inherit (self'.packages)
    # list all universally compatible packages from ./../packages
    dns-dynamic-primary-reflector
    librespot-auth
    nft-update-addresses
    organize
    pdfpagecount
    streamlined-client
    zfs-tools
    ;
}
