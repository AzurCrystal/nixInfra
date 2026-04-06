{ inputs, ... }:
{
  flake.modules.nixos.greencloud.imports = with inputs.self.modules.nixos; [
    server
    podman
  ];
}
