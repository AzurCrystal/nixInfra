{
  flake.modules.nixos.telegram =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".local/share/TelegramDesktop"
            ];
          };
        };
      };
    };
  flake.modules.homeManager.telegram =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [ telegram-desktop ];

      xdg.mimeApps.defaultApplications = {
        "x-scheme-handler/tg" = [ "org.telegram.desktop.desktop " ];
      };
    };
}
