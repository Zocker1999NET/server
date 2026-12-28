{ lib, self, ... }@flakeArg:
let
  inherit (lib.lists) singleton;
in
{
  modules = [

    # inference provider
    {
      services.ollama = {
        enable = true;
        # best list I could find: https://modelpiper.com/blog/ollama-environment-variables
        environmentVariables = {
          OLLAMA_CONTEXT_LENGTH = "8192";
          OLLAMA_MAX_QUEUE = "128";
          OLLAMA_NO_CLOUD = "1";
          OLLAMA_NUM_PARALLEL = "1";
        };
        loadModels = [
          "hf.co/Aleph-Alpha/Bienenelfe-Mini-GGUF:Q6_K" # 10.8 GiB, 12B parameters
          "qwen3-embedding:4b" # 2.5 GiB
        ];
        host = "[::]";
        port = 11434;
        openFirewall = true;
        syncModels = true; # delete unlisted models
      };
    }

    # config
    {
      x-banananetwork = {
        useable.enable = true;
        vmCommon.enable = true;
      };
    }

    # host config
    {
      networking = {
        hostName = "ollama-cpu";
        domain = "boreth.pve.6nw.de";
      };
    }

    # hardware
    self.outputs.nixosProfiles.pveGuest

    # installation state
    {
      system.stateVersion = "26.11";
      x-banananetwork.vmDisko = {
        generation = "ext4-1";
        mainDiskName = "main";
      };
      x-banananetwork.sshHostPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP0oXLpThfZkGkp8w8gxnCAo7RCiNoUVHQgEG9wIocQy root@ollama-cpu.boreth.pve.6nw.de 2026-12-23";
    }

  ];
  system = "x86_64-linux";
}
