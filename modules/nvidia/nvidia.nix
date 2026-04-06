{
  flake.modules.nixos.nvidia =
    { config, pkgs, ... }:

    {
      boot.initrd.kernelModules = [
        "nvidia"
        "nvidia_drm"
        "nvidia_modeset"
        "nvidia_uvm"
      ];

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          nvidia-vaapi-driver
        ];
      };
      services.xserver.videoDrivers = [ "nvidia" ];
      environment.systemPackages = with pkgs; [
        libva-utils
      ];
      hardware.nvidia = {
        open = true;
        package = config.boot.kernelPackages.nvidiaPackages.beta;
        nvidiaPersistenced = true;
      };
      environment.variables = {
        MOZ_DISABLE_RDD_SANDBOX = "1";
        GBM_BACKEND = "nvidia-drm";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        NVD_BACKEND = "direct";
        LIBVA_DRIVER_NAME = "nvidia";
      };
    };
}
