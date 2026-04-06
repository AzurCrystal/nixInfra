{ ... }:
{
  flake.modules.nixos.minecraft =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = with pkgs; [
        prismlauncher
        graalvmPackages.graalvm-ce
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".local/share/PrismLauncher"
            ];
          };
        };
      };
    };
}
