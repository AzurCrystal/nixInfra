{ ... }:
{
  flake.modules.homeManager.teamspeak =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        teamspeak6-client
      ];

    };
  flake.modules.nixos.teamspeak =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".config/TeamSpeak"
            ];
          };
        };
      };
    };
}
