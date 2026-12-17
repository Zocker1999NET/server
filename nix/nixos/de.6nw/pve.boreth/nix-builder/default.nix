{ self, ... }:
{
  modules = [

    ./srv-autoPush
    ./srv-autoUpdate

    # publish nix store via http
    (
      { config, pkgs, ... }:
      {
        # verify it works with: http://[fde3:b424:b5ce:1:be24:11ff:feb5:580c]:5000/nix-cache-info
        services.nix-serve = {
          enable = true;
          bindAddress = "*6"; # kernel's bindv6only=0 makes it dual-stack
          port = 5000;
          openFirewall = true;
          # nix-serve was deprecated, see https://github.com/NixOS/nixpkgs/issues/596437#issuecomment-7763536599
          package = pkgs.nix-serve-ng;
          secretKeyFile = config.secrix.services.nix-serve.secrets.secretKeyFile.decrypted.path;
        };
        # nix-store --generate-binary-cache-key nix-builder.boreth.pve.6nw.de-1 ./secret ./public
        secrix.services.nix-serve.secrets.secretKeyFile.encrypted.file = ./secretKeyFile;
      }
    )

    (
      { config, ... }:
      {
        nix = {
          settings = {
            # re-configure gc for longer preservation
            max-free = 10 * 1024 * 1024 * 1024;
            min-free = 5 * 1014 * 1024 * 1024;
            # harden nix daemon by restricting users allowing to access daemon (submodules will configure that accordingly)
            allowed-users = [ ];
          };
        };
      }
    )

    # provides remote builder with user nix-ssh
    self.outputs.nixosProfiles.nixSshBuilder

    # config
    (
      { config, pkgs, ... }:
      {
        networking = {
          hostName = "nix-builder";
          domain = "boreth.pve.6nw.de";
        };
        x-banananetwork = {
          useable.enable = true;
          vmCommon.enable = true;
        };
      }
    )

    # hardware
    self.outputs.nixosProfiles.pveGuest

    # installation state
    {
      system.stateVersion = "25.05";
      x-banananetwork.vmDisko = {
        generation = "ext4-1";
        mainDiskName = "main";
      };
      x-banananetwork.sshHostPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFVPIdZSEEc279bar6k8FEwH71IdeNKkN2YE1/yojz4i root@nix-builder.boreth.pve.6nw.de 2025-07-19";
    }

  ];
  system = "x86_64-linux";
}
