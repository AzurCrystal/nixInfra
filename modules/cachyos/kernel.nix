{ inputs, ... }:
{
  flake-file.inputs = {
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs = {
        flake-parts.follows = "flake-parts";
      };
    };
  };

  flake.modules.nixos.chaotic =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
      boot.kernelPackages = lib.mkForce pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;
      boot.zfs.package = config.boot.kernelPackages.zfs_cachyos;

      hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.beta;

      services.scx = {
        enable = true;
        scheduler = "scx_bpfland";
      };
    };
}
