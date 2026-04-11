{
  flake.modules.nixos.hyprland =
    {
      lib,
      pkgs,
      ...
    }:
    {
      services.displayManager = {
        autoLogin.enable = false;
        defaultSession = "hyprland-uwsm";
        sddm.enable = lib.mkForce false;
      };

      services.greetd.enable = true;

      programs.regreet = {
        enable = true;
        cageArgs = [
          "-s"
          "-m"
          "last"
        ];

        theme = {
          package = pkgs.dracula-theme;
          name = "Dracula";
        };

        iconTheme = {
          package = pkgs.dracula-icon-theme;
          name = "Dracula";
        };

        cursorTheme = {
          package = pkgs.dracula-theme;
          name = "Dracula-cursors";
        };

        font = {
          package = pkgs.noto-fonts;
          name = "Noto Sans";
          size = 16;
        };

        settings = {
          GTK.application_prefer_dark_theme = true;

          appearance.greeting_msg = "Welcome back!";

          widget.clock = {
            format = "%a %H:%M";
            resolution = "500ms";
            label_width = 150;
          };

          commands = {
            reboot = [
              "loginctl"
              "reboot"
            ];
            poweroff = [
              "loginctl"
              "poweroff"
            ];
          };
        };

        extraCss = ''
          window {
            background: transparent;
          }

          box#body {
            background: rgba(40, 42, 54, 0.92);
            border-radius: 16px;
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.45);
          }

          entry {
            min-height: 40px;
            border-radius: 10px;
          }

          button {
            border-radius: 10px;
          }
        '';
      };
    };
}
