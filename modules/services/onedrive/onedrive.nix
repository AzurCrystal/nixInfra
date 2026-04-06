{
  flake.modules.nixos.onedrive =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt."/nix/persistence".users.${userName}.directories = [
        ".config/onedrive"
        "OneDrive"
      ];

    };

  flake.modules.homeManager.onedrive =
    { ... }:
    {
      programs.onedrive = {
        enable = true;
      };
    };
}
