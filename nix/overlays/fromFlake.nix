{ ... }@flakeArg:
{ self', ... }@systemArg:
final: prev: {
  inherit (self'.packages)
    # list all universally compatible packages from ./../packages
    dns-dynamic-primary-reflector
    nft-update-addresses
    organize
    pdfpagecount
    streamlined-client
    zfs-tools
    ;
}
