{ ... }:

{
  flake.modules.homeManager.hyprland =
    {
      osConfig,
      ...
    }:
    let
      generalFont = osConfig.local.theme.fonts.general;
      mkFontSpec = font: "${font.family} ${builtins.toString font.size}";
      wallpaperPath = toString ./background.jpg;
    in
    {
      services = {
        blueman-applet.enable = osConfig.services.blueman.enable;

        cliphist.enable = true;

        hypridle = {
          enable = true;
          settings = {
            general = {
              lock_cmd = "pidof hyprlock || hyprlock";
              before_sleep_cmd = "loginctl lock-session";
              after_sleep_cmd = "hyprctl dispatch dpms on";
            };

            listener = [
              {
                timeout = 900;
                on-timeout = "loginctl lock-session";
              }
              {
                timeout = 960;
                on-timeout = "hyprctl dispatch dpms off";
                on-resume = "hyprctl dispatch dpms on";
              }
            ];
          };
        };

        hyprpaper = {
          enable = true;
          settings = {
            splash = false;
            preload = [ wallpaperPath ];
            wallpaper = [
              {
                monitor = "";
                path = wallpaperPath;
                fit_mode = "cover";
              }
            ];
          };
        };

        hyprpolkitagent.enable = true;

        mako = {
          enable = true;
          settings = {
            anchor = "top-right";
            background-color = "#1e1e2e";
            border-color = "#89b4fa";
            border-radius = 8;
            border-size = 2;
            default-timeout = 5000;
            font = mkFontSpec generalFont;
            height = 120;
            margin = 16;
            padding = 14;
            text-color = "#cdd6f4";
            width = 360;
          };
        };

        network-manager-applet.enable = osConfig.networking.networkmanager.enable;
        wl-clip-persist.enable = true;
        xembed-sni-proxy.enable = true;
      };
    };
}
