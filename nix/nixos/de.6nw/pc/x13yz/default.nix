{
  inputs,
  lib,
  self,
  ...
}@flakeArg:
let
  inherit (lib.lists) singleton;
in
{
  modules = [

    # workaround for wacom bug making pen unusable after suspend/resume
    # probably: https://github.com/linuxwacom/input-wacom/issues/299
    (
      { pkgs, ... }:
      {
        environment.systemPackages = singleton (
          pkgs.writeShellApplication {
            name = "wacom-suspend-fix";
            text = ''
              sudo modprobe -r wacom
              sudo modprobe wacom
            '';
          }
        );
      }
    )

    # boot/system settings for "frontend" devices
    # TODO move to shared module
    (
      { pkgs, ... }:
      {
        boot = {
          initrd.systemd.enable = true; # required for password input to be handled by Plymouth
        };
        # source: https://wiki.nixos.org/wiki/Plymouth#Usage
        boot = {
          plymouth = {
            enable = true;
            theme = "hexagon_red";
            themePackages = with pkgs; [
              (adi1090x-plymouth-themes.override {
                selected_themes = [ "hexagon_red" ];
              })
            ];
            # needs manual configuration, see `man tpm2-totp` for details (from NixOS manual)
            # used: sudo tpm2-totp generate -P "$(cat)" -p 0,1,2,4,5,6,7,8,9,10,11,12,13,14
            # (any PCRs except including peripheral HW (3) & LUKS key (15))
            # TODO needs also manual reseal after each upgrade, put into service & upstream
            tpm2-totp.enable = true;
          };
          # enable "silent boot"
          consoleLogLevel = 3;
          initrd.verbose = false;
          kernelParams = [
            "quiet"
            "udev.log_priority=3"
            "rd.systemd.show_status=auto"
          ];
          loader.timeout = 0; # systemd-boot will still appear when holding any key while booting, see loader.conf(5)
        };
      }
    )

    # host config
    {
      networking.domain = "pc.6nw.de";
      networking.hostName = "x13yz";
      services.fprintd.enable = true;
      x-banananetwork.frontend.enable = true;
    }

    # enable building for foreign architectures (needed for other NixOS configurations in this flake)
    self.outputs.nixosProfiles.nixCrossArchEmulation

    # hardware
    {
      # TODO check if required & hide into modules
      boot = {
        initrd = {
          availableKernelModules = [
            "nvme" # nvme (probably required for booting)
            "rtsx_pci_sdmmc" # probably for SD card (required for booting?)
            "xhci_pci" # for USB 3.0 (required for booting?)
          ];
          kernelModules = [
            "dm-snapshot" # pseudo-required for LVM
          ];
        };
        kernelModules = [
          "kvm-intel" # do not know if that is required here?
        ];
      };
    }
    self.outputs.nixosProfiles.blade
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x13-yoga
    {
      hardware.cpu.type = "intel";
      hardware.graphics.intel.enable = true;
      programs.captive-browser.interface = "wlp0s20f3";
      x-banananetwork.frontend.convertable = true;
    }
    {
      services.log-wakeup-reason.enable = true;
    }

    # state
    {
      boot.initrd.luks.devices."luks-herske.lvm.6nw.de" = {
        device = "/dev/disk/by-uuid/16b8f83d-0450-4c4d-9964-788575a31eec";
        preLVM = true;
        allowDiscards = true;
      };
      fileSystems."/" = {
        device = "/dev/disk/by-uuid/c93557db-e7c5-46ef-9cd8-87eb7c5753dc";
        fsType = "ext4";
        options = [ "relatime" ];
      };
      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/5F9A-9A2D";
        fsType = "vfat";
        options = [
          "uid=0"
          "gid=0"
          "fmask=0077"
          "dmask=0077"
        ];
      };
      swapDevices = [ { device = "/dev/disk/by-uuid/8482463b-ceb3-40b3-abef-b49df2de88e5"; } ];
      system.stateVersion = "24.05";
      x-banananetwork.sshHostPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG71dtqG/c0AiFBN9OxoLD35TDQm3m8LXj/BQw60PE0h root@x13yz.pc.6nw.de 2024-07-01";
    }

  ];
  system = "x86_64-linux";
}
