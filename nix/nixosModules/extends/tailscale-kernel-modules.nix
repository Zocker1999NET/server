{ config, lib, ... }:
let
  cfg = config.services.tailscale;
  inherit (lib.modules) mkIf;
in
{

  _class = "nixos";

  config = mkIf cfg.enable {

    # need to ensure modules needed are loaded before locking module loading,
    # (FYI Tailscale always inserts rules, even when no routes are advertised)
    boot.kernelModules = mkIf config.security.lockKernelModules [
      "nf_nat"
      "nf_tables"
      "nft_chain_nat"
      "nft_compat"
      "xt_MASQUERADE"
      "xt_connmark"
      "xt_conntrack"
      "xt_mark"
    ];

  };

}
