{ inputs, ... }:
{
  flake.modules.nixos.router.imports = with inputs.self.modules.nixos; [
    kea
    network-dispatcher
    dae
    tailscale
  ];
}
