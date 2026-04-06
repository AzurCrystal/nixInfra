{ inputs, ... }:
{
  flake.modules.nixos.nixos.imports = with inputs.self.modules.nixos; [
    nix
    doc
    base
    infra
    inventory
    aiStack
    users

    # All these are GPT/UEFI hosts with systemd-boot and zfs
    boot
    zfs
    preservation
    vaultix
    ssh
    reverseProxy
    # Maybe in os specific configuration
    # disko

    # HomeManager should be chosen in profile-specific args
    # homeManager

  ];
}
