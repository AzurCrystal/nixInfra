{ ... }:
{

  flake.modules.nixos.router =
    {
      config,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "ahci"
        "xhci_pci"
        "usbhid"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [
        "kvm-amd"
        "it87"
        "drivetemp"
      ];
      boot.extraModulePackages = with config.boot.kernelPackages; [ it87 ];
      boot.kernelParams = [
        "acpi_enforce_resources=lax"
      ];
      boot.extraModprobeConfig = ''
        options it87 ignore_resource_conflict=1 force_id=0x8628
      '';

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
