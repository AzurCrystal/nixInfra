{ ... }:
{
  flake.modules.nixos.direnv =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".local/share/direnv"
            ];
          };
        };
      };
    };

  flake.modules.homeManager.direnv =
    { ... }:
    {
      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
}
