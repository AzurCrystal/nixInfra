{ ... }:
{
  flake.modules.nixos.mcp =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.mcp-nixos
      ];

    };
}
