{ ... }:
{
  flake.modules.nixos.minecraft-server =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        graalvmPackages.graalvm-oracle
      ];
    };
}
