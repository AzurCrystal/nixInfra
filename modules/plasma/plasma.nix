{ inputs, ... }:

{
  flake-file.inputs = {
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  flake.modules.nixos.plasma =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      services.desktopManager.plasma6 = {
        enable = true;
        enableQt5Integration = true;
      };

      environment.systemPackages = with pkgs.kdePackages; [
        kcalc
      ];

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        konsole
      ];

      qt = {
        enable = true;
        platformTheme = "kde";
      };

      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };

      preservation.preserveAt."/nix/persistence".users.${userName} = {
        directories = [
          ".local/share/kwalletd"
        ];
        files = [
          ".config/kwinoutputconfig.json"
        ];
      };

      home-manager.sharedModules = [
        inputs.plasma-manager.homeModules.plasma-manager
      ];
    };

  flake.modules.homeManager.plasma =
    { osConfig, ... }:
    let
      userName = osConfig.local.identity.username;
    in
    {
      programs.plasma = {
        enable = true;
        overrideConfig = true;
        workspace = {
          lookAndFeel = "org.kde.breezedark.desktop";
        };
        panels = [
          {
            location = "bottom";
            floating = false;
            hiding = "none";
            lengthMode = "fill";
            height = 44;
            screen = 0;
            widgets = [
              {
                name = "org.kde.plasma.kickoff";
                config = {
                  General = {
                    icon = "nix-snowflake-white";
                  };
                };
              }
              "org.kde.plasma.pager"
              "org.kde.plasma.marginsseparator"
              {
                iconTasks = {
                  launchers = [
                    "applications:org.kde.dolphin.desktop"
                    "applications:Alacritty.desktop"
                    "applications:zen-twilight.desktop"
                    #"applications:emacsclient.desktop"
                    "applications:qq.desktop"
                    "applications:cursor.desktop"
                    "applications:wechat.desktop"
                  ];
                  behavior.showTasks = {
                    onlyInCurrentScreen = true;
                    onlyInCurrentDesktop = false;
                    onlyInCurrentActivity = true;
                    onlyMinimized = false;
                  };
                };
              }
              "org.kde.plasma.marginsseparator"
              {
                systemTray = { };
              }
              {
                digitalClock = {
                  date = {
                    enable = true;
                    position = "belowTime";
                  };
                  time = {
                    showSeconds = "always";
                  };
                  calendar = {
                    firstDayOfWeek = "monday";
                    plugins = [
                      "alternatecalendar"
                      "holidaysevents"
                    ];
                  };
                };
              }
              "org.kde.plasma.showdesktop"
            ];
          }
          {
            location = "bottom";
            floating = false;
            hiding = "none";
            lengthMode = "fill";
            height = 44;
            screen = 1;
            widgets = [
              {
                name = "org.kde.plasma.kickoff";
                config = {
                  General = {
                    icon = "nix-snowflake-white";
                  };
                };
              }
              "org.kde.plasma.marginsseparator"
              {
                iconTasks = {
                  launchers = [
                  ];
                  behavior.showTasks = {
                    onlyInCurrentScreen = true;
                    onlyInCurrentDesktop = false;
                    onlyInCurrentActivity = true;
                    onlyMinimized = false;
                  };
                };
              }
              "org.kde.plasma.marginsseparator"
              "org.kde.plasma.showdesktop"
            ];
          }
        ];
        input = {
          keyboard = {
            model = "pc104";
            numlockOnStartup = "on";
            options = [ "ctrl:swapcaps" ];
          };
          mice = [
            {
              name = "Logitech G502 HERO Gaming Mouse";
              vendorId = "046d";
              productId = "c08b";
              accelerationProfile = "none";
            }
          ];
        };

        fonts = {
          fixedWidth = {
            family = "Monospace";
            pointSize = 10;
          };
          menu = {
            family = "Serif";
            pointSize = 10;
          };
          small = {
            family = "Serif";
            pointSize = 8;
          };
          toolbar = {
            family = "Serif";
            pointSize = 10;
          };
          general = {
            family = "Serif";
            pointSize = 10;
          };
        };

        powerdevil.AC = {
          autoSuspend.action = "nothing";
          turnOffDisplay.idleTimeout = 900;
        };

        shortcuts = {
          "services/Alacritty.desktop".New = "Meta+Return";
        };
        configFile = {
          plasma_calendar_alternatecalendar.General = {
            calendarSystem = "Chinese";
            dateOffset = 0;
          };
          kdeglobals.General = {
            XftAntialias = true;
            XftHintStyle = "hintslight";
            XftSubPixel = "rgb";
            TerminalService = "Alacritty.desktop";
            TerminalApplication = "alacritty";
          };
          kwinrc.Wayland.InputMethod = {
            value = "/etc/profiles/per-user/${userName}/share/applications/fcitx5-wayland-launcher.desktop";
            shellExpand = true;
          };

          # AUTO GENERATED

          baloofilerc."Basic Settings"."Indexing-Enabled" = false;
          "kded5rc"."Module-device_automounter"."autoload" = true;
          "kdeglobals"."Locale"."BinaryUnitDialect" = 1;
          "kwalletrc"."Wallet"."First Use" = false;
          "kwinrc"."Desktops"."Id_1" = "908f7b9f-f159-4727-92a7-48c71d807200";
          "kwinrc"."Desktops"."Number" = 1;
          "kwinrc"."Desktops"."Rows" = 1;
          "kwinrc"."EdgeBarrier"."CornerBarrier" = false;
          "kwinrc"."Tiling"."padding" = 4;
          "kwinrc"."Xwayland"."Scale" = 1;
          "kxkbrc"."Layout"."DisplayNames" = "";
          "kxkbrc"."Layout"."LayoutList" = "us";
          "kxkbrc"."Layout"."Use" = true;
          "kxkbrc"."Layout"."VariantList" = "";
          "plasma-localerc"."Formats"."LANG" = "zh_CN.UTF-8";
          "plasmarc"."Wallpapers"."usersWallpapers" = "";
        };
        dataFile = {

        };
      };
    };
}
