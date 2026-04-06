{
  flake.lib.nixCacheProfiles.cuda = {
    extraSubstituters = [
      "https://cache.nixos-cuda.org"
    ];
    extraTrustedPublicKeys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };

  flake.modules.nixos.nvidia =
    { config, pkgs, ... }:

    {
      local.nix.cacheProfiles = [ "cuda" ];

      nixpkgs.config.cudaSupport = true;

      hardware.nvidia-container-toolkit.enable = true;

      programs.nix-ld.enable = true;
      # programs.nix-required-mounts.enable = true;
      # programs.nix-required-mounts.presets.nvidia-gpu.enable = true;

      environment.systemPackages = with pkgs; [
        cudatoolkit
        cudatoolkit.lib
        cudaPackages.cuda_nvml_dev
        # cudaPackages.cudnn
        libGL
        libGLU
      ];

      environment.sessionVariables = {
        CUDA_PATH = "${pkgs.cudatoolkit}";
        LD_LIBRARY_PATH = [
          "${config.hardware.nvidia.package}/lib"
          "${pkgs.cudaPackages.cuda_nvml_dev}/lib"
          "${pkgs.ncurses5}/lib"
        ];
      };
    };

}
