{ ... }:

{
  flake.modules.homeManager.hyprland =
    {
      lib,
      pkgs,
      ...
    }:
    let
      launcherCommand = "${lib.getExe pkgs.rofi} -show drun";
    in
    {
      wayland.windowManager.hyprland = {
        enable = true;
        package = null;
        portalPackage = null;

        # UWSM already owns the graphical session target lifecycle.
        systemd.enable = false;

        settings = {
          "$mod" = "SUPER";
          "$terminal" = "alacritty";
          "$launcher" = launcherCommand;
          "$locker" = "hyprlock";

          monitor = [
            "DP-2,preferred,0x0,1"
            "DP-1,preferred,1920x0,1"
          ];

          input = {
            kb_layout = "us";
            kb_options = "ctrl:swapcaps";
            follow_mouse = 1;
          };

          general = {
            gaps_in = 4;
            gaps_out = 8;
            border_size = 2;
            resize_on_border = true;
            layout = "dwindle";
            "col.active_border" = "rgba(89b4faff) rgba(f5c2e7ff) 45deg";
            "col.inactive_border" = "rgba(585b70ff)";
          };

          decoration = {
            rounding = 8;
            blur = {
              enabled = true;
              size = 6;
              passes = 2;
            };
            shadow = {
              enabled = true;
              range = 8;
              render_power = 2;
            };
          };

          dwindle = {
            pseudotile = false;
            preserve_split = true;
          };

          misc = {
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
            key_press_enables_dpms = true;
            mouse_move_enables_dpms = true;
          };
        };
      };
    };
}
