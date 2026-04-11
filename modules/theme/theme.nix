{
  flake.modules.nixos.theme =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
      fontType = types.submodule {
        options = {
          family = mkOption {
            type = types.str;
            description = "Font family name.";
          };
          size = mkOption {
            type = types.ints.positive;
            description = "Font size in points.";
          };
        };
      };
    in
    {
      options.local.theme.fonts = {
        general = mkOption {
          type = fontType;
          default = {
            family = "Serif";
            size = 10;
          };
          description = "Default UI font shared across desktop environments.";
        };
        small = mkOption {
          type = fontType;
          default = {
            family = "Serif";
            size = 8;
          };
          description = "Smaller companion font for dense desktop UI.";
        };
        fixedWidth = mkOption {
          type = fontType;
          default = {
            family = "Monospace";
            size = 10;
          };
          description = "Monospace font shared by terminal-style surfaces.";
        };
        windowTitle = mkOption {
          type = fontType;
          default = {
            family = "Noto Sans";
            size = 10;
          };
          description = "Window-title font for environments that expose it.";
        };
      };

      config.programs.dconf.enable = true;
    };

  flake.modules.homeManager.theme =
    { pkgs, osConfig, ... }:
    let
      desktopFonts = osConfig.local.theme.fonts;
      generalFont = desktopFonts.general;
      fixedWidthFont = desktopFonts.fixedWidth;
      mkQtFont = font: "\"${font.family},${builtins.toString font.size}\"";
    in
    {
      dconf.enable = true;

      gtk = {
        enable = true;
        font = {
          name = generalFont.family;
          size = generalFont.size;
        };
        theme = {
          name = "Dracula";
          package = pkgs.dracula-theme;
        };
        gtk4.theme = {
          name = "Dracula";
          package = pkgs.dracula-theme;
        };
        iconTheme = {
          name = "Dracula";
          package = pkgs.dracula-icon-theme;
        };
        cursorTheme = {
          name = "Dracula-cursors";
          package = pkgs.dracula-theme;
          size = 24;
        };
        colorScheme = "dark";
      };

      qt = {
        enable = true;
        platformTheme.name = "qtct";
        style.name = "kvantum";

        kvantum = {
          enable = true;
          themes = [ pkgs.dracula-theme ];
          settings.General.theme = "Dracula";
        };

        qt5ctSettings = {
          Appearance = {
            icon_theme = "Dracula";
            standard_dialogs = "xdgdesktopportal";
            style = "kvantum";
          };
          Fonts = {
            fixed = mkQtFont fixedWidthFont;
            general = mkQtFont generalFont;
          };
        };

        qt6ctSettings = {
          Appearance = {
            icon_theme = "Dracula";
            standard_dialogs = "xdgdesktopportal";
            style = "kvantum";
          };
          Fonts = {
            fixed = mkQtFont fixedWidthFont;
            general = mkQtFont generalFont;
          };
        };
      };
    };
}
