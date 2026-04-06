{ inputs, ... }:
{
  flake.modules.nixos.aliyun.imports = with inputs.self.modules.nixos; [
    server
    headscale
    tailscale
    headplane
    planarally
  ];
}
