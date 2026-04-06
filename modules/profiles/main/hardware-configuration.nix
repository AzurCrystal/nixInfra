{
  flake.modules.nixos.main =
    {
      config,
      lib,
      modulesPath,
      pkgs,
      ...
    }:

    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [
      ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      environment.systemPackages = [
        pkgs.cifs-utils
      ];

      fileSystems."/" = {
        device = "rpool/system/root";
        fsType = "zfs";
        options = [ "zfsutil" ];
      };

      fileSystems."/nix" = {
        device = "rpool/system/nix";
        fsType = "zfs";
        options = [
          "zfsutil"
          "x-gvfs-hide"
        ];
      };

      fileSystems."/nix/persistence" = {
        device = "rpool/system/persistence";
        fsType = "zfs";
        options = [
          "zfsutil"
          "x-gvfs-hide"
        ];
        neededForBoot = true;
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/4C68-19AB";
        fsType = "vfat";
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };

      fileSystems."/mnt/work" = {
        device = "//router.local/work";
        fsType = "cifs";
        options =
          let
            automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s,user,users";
          in
          [ "${automount_opts},username=guest,password=\"\",uid=1000,gid=100" ];
      };

      swapDevices = [
        { device = "/dev/disk/by-uuid/38f704de-2211-46d4-9c73-7b3a5b376335"; }
      ];

      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
