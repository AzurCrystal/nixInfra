{
  flake.modules.nixos.office =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt."/nix/persistence" = {
        users.${userName}.directories = [
          ".config/libreoffice"
        ];
      };
    };

  flake.modules.homeManager.office =
    { pkgs, ... }:

    {
      home.packages = with pkgs; [
        libreoffice-qt6-fresh
      ];
    };
}
