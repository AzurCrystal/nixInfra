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
    {
      lib,
      pkgs,
      config,
      osConfig,
      ...
    }:
    let
      userName = osConfig.local.identity.username;
      desktopFonts = osConfig.local.theme.fonts;
      fcitx5WaylandLauncherDesktop =
        "/etc/profiles/per-user/${userName}/share/applications/fcitx5-wayland-launcher.desktop";
      generalFontFamily = desktopFonts.general.family;
      generalFontPointSize = desktopFonts.general.size;
      menuFontFamily = generalFontFamily;
      menuFontPointSize = generalFontPointSize;
      smallFontFamily = desktopFonts.small.family;
      smallFontPointSize = desktopFonts.small.size;
      toolbarFontFamily = generalFontFamily;
      toolbarFontPointSize = generalFontPointSize;
      fixedWidthFontFamily = desktopFonts.fixedWidth.family;
      fixedWidthFontPointSize = desktopFonts.fixedWidth.size;
      windowTitleFontFamily = desktopFonts.windowTitle.family;
      windowTitleFontPointSize = desktopFonts.windowTitle.size;
      keyboardLayout = "us";
      keyboardVariant = "";
      keyboardDisplayName = "";
      keyboardModel = "pc104";
      keyboardOptions = "ctrl:swapcaps";
      kwinOverviewBorderActivate = 9;
      kwinXwaylandScale = 1;
      kwinTilingPadding = 4;
      powerdevilTurnOffDisplayIdleTimeout = 900;
      powerdevilTurnOffDisplayIdleTimeoutWhenLocked = 20;
      powerdevilAutoSuspendAction = 0;
      mkQFont =
        family: pointSize:
        "${family},${builtins.toString pointSize},-1,5,400,0,0,0,0,0,0,0,0,0,0,1";
      useKWinManagedFcitx5 =
        config.i18n.inputMethod.enable
        && config.i18n.inputMethod.type == "fcitx5"
        && config.i18n.inputMethod.fcitx5.waylandFrontend;
      plasmaStartupConfigSync = pkgs.writeShellScript "plasma-startup-config-sync" ''
        set -eu

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key DisplayNames '${keyboardDisplayName}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key LayoutList '${keyboardLayout}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key Model '${keyboardModel}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key Options '${keyboardOptions}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key ResetOldOptions true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key Use true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key VariantList '${keyboardVariant}'

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/powerdevilrc" --group AC --group Display --key TurnOffDisplayIdleTimeoutSec ${builtins.toString powerdevilTurnOffDisplayIdleTimeout}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/powerdevilrc" --group AC --group Display --key TurnOffDisplayIdleTimeoutWhenLockedSec ${builtins.toString powerdevilTurnOffDisplayIdleTimeoutWhenLocked}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/powerdevilrc" --group AC --group SuspendAndShutdown --key AutoSuspendAction ${builtins.toString powerdevilAutoSuspendAction}

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Desktops --key Number 1
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Desktops --key Rows 1
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group EdgeBarrier --key CornerBarrier false
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Effect-overview --key BorderActivate ${builtins.toString kwinOverviewBorderActivate}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Tiling --key padding ${builtins.toString kwinTilingPadding}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Xwayland --key Scale ${builtins.toString kwinXwaylandScale}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group 'services/Alacritty.desktop' --key New 'Meta+Return'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group plasmashell --key 'next activity' 'Meta+A,none,遍历活动'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group plasmashell --key 'previous activity' 'Meta+Shift+A,none,遍历活动 (反向)'

        ${lib.optionalString useKWinManagedFcitx5 ''
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Wayland --key InputMethod '${fcitx5WaylandLauncherDesktop}'
        ''}
      '';
      plasmaRuntimeConfigSync = pkgs.writeShellScript "plasma-runtime-config-sync" ''
        set -eu

        if [ "''${XDG_CURRENT_DESKTOP:-}" != "KDE" ]; then
          exit 0
        fi

        # Plasma components still rewrite a few user config files during the
        # early session startup window. Wait until the workspace is up, then
        # reapply only the known drifting keys instead of broad repo-local
        # ownership of whole files.
        ${pkgs.coreutils}/bin/sleep 20

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key XftAntialias true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key XftHintStyle 'hintfull'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key XftSubPixel 'rgb'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key TerminalService 'Alacritty.desktop'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key TerminalApplication 'alacritty'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key fixed '${mkQFont fixedWidthFontFamily fixedWidthFontPointSize}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key font '${mkQFont generalFontFamily generalFontPointSize}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key menuFont '${mkQFont menuFontFamily menuFontPointSize}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key smallestReadableFont '${mkQFont smallFontFamily smallFontPointSize}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key toolBarFont '${mkQFont toolbarFontFamily toolbarFontPointSize}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kdeglobals" --group WM --key activeFont '${mkQFont windowTitleFontFamily windowTitleFontPointSize}'

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key DisplayNames '${keyboardDisplayName}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key LayoutList '${keyboardLayout}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key Model '${keyboardModel}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key Options '${keyboardOptions}'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key ResetOldOptions true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key Use true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kxkbrc" --group Layout --key VariantList '${keyboardVariant}'

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/powerdevilrc" --group AC --group Display --key TurnOffDisplayIdleTimeoutSec ${builtins.toString powerdevilTurnOffDisplayIdleTimeout}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/powerdevilrc" --group AC --group Display --key TurnOffDisplayIdleTimeoutWhenLockedSec ${builtins.toString powerdevilTurnOffDisplayIdleTimeoutWhenLocked}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/powerdevilrc" --group AC --group SuspendAndShutdown --key AutoSuspendAction ${builtins.toString powerdevilAutoSuspendAction}

        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Desktops --key Number 1
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Desktops --key Rows 1
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group EdgeBarrier --key CornerBarrier false
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Effect-overview --key BorderActivate ${builtins.toString kwinOverviewBorderActivate}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Tiling --key padding ${builtins.toString kwinTilingPadding}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Xwayland --key Scale ${builtins.toString kwinXwaylandScale}
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group 'services/Alacritty.desktop' --key New 'Meta+Return'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group plasmashell --key 'next activity' 'Meta+A,none,遍历活动'
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group plasmashell --key 'previous activity' 'Meta+Shift+A,none,遍历活动 (反向)'

        ${lib.optionalString useKWinManagedFcitx5 ''
        ${pkgs.systemd}/bin/systemctl --user stop 'app-org.fcitx.Fcitx5@autostart.service' >/dev/null 2>&1 || true
        ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/kwinrc" --group Wayland --key InputMethod '${fcitx5WaylandLauncherDesktop}'
        ${pkgs.systemd}/bin/systemctl --user stop fcitx5-daemon.service >/dev/null 2>&1 || true
        ''}

        ${pkgs.systemd}/bin/systemctl --user restart plasma-kglobalaccel.service >/dev/null 2>&1 || true
        ${pkgs.systemd}/bin/busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
        ${pkgs.systemd}/bin/busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement reparseConfiguration >/dev/null 2>&1 || true
        ${pkgs.systemd}/bin/busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement org.kde.Solid.PowerManagement refreshStatus >/dev/null 2>&1 || true
      '';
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
                  popupHeight = 518;
                  popupWidth = 609;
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
                    "applications:code.desktop"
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
                name = "org.kde.plasma.systemtray";
                config = {
                  popupHeight = 432;
                  popupWidth = 432;
                  General = {
                    extraItems = [
                      "org.kde.plasma.cameraindicator"
                      "org.kde.plasma.clipboard"
                      "org.kde.plasma.mediacontroller"
                      "org.kde.plasma.devicenotifier"
                      "org.kde.plasma.manage-inputmethod"
                      "org.kde.plasma.notifications"
                      "org.kde.plasma.weather"
                      "org.kde.plasma.networkmanagement"
                      "org.kde.plasma.keyboardindicator"
                      "org.kde.plasma.bluetooth"
                      "org.kde.kscreen"
                      "org.kde.plasma.keyboardlayout"
                      "org.kde.plasma.brightness"
                      "org.kde.plasma.battery"
                      "org.kde.plasma.volume"
                      "org.kde.plasma.printmanager"
                    ];
                  };
                };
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
                  settings = {
                    popupHeight = 400;
                    popupWidth = 560;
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
                  popupHeight = 400;
                  popupWidth = 560;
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
            layouts = [
              {
                layout = keyboardLayout;
                variant = keyboardVariant;
                displayName = keyboardDisplayName;
              }
            ];
            model = keyboardModel;
            numlockOnStartup = "on";
            options = [ keyboardOptions ];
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
            family = fixedWidthFontFamily;
            pointSize = fixedWidthFontPointSize;
          };
          menu = {
            family = menuFontFamily;
            pointSize = menuFontPointSize;
          };
          small = {
            family = smallFontFamily;
            pointSize = smallFontPointSize;
          };
          toolbar = {
            family = toolbarFontFamily;
            pointSize = toolbarFontPointSize;
          };
          general = {
            family = generalFontFamily;
            pointSize = generalFontPointSize;
          };
          windowTitle = {
            family = windowTitleFontFamily;
            pointSize = windowTitleFontPointSize;
          };
        };

        kwin = {
          virtualDesktops = {
            number = 1;
            rows = 1;
          };
          cornerBarrier = false;
          tiling.padding = kwinTilingPadding;
        };

        powerdevil.AC = {
          autoSuspend.action = "nothing";
          turnOffDisplay = {
            idleTimeout = powerdevilTurnOffDisplayIdleTimeout;
            idleTimeoutWhenLocked = powerdevilTurnOffDisplayIdleTimeoutWhenLocked;
          };
        };

        shortcuts = {
          "services/Alacritty.desktop".New = "Meta+Return";
          plasmashell = {
            "next activity" = "Meta+A";
            "previous activity" = "Meta+Shift+A";
          };
        };
        configFile = lib.mkMerge [
          {
            plasma_calendar_alternatecalendar.General = {
              calendarSystem = "Chinese";
              dateOffset = 0;
            };
            kdeglobals.General = {
              XftAntialias = true;
              XftHintStyle = "hintfull";
              XftSubPixel = "rgb";
              TerminalService = "Alacritty.desktop";
              TerminalApplication = "alacritty";
            };

            # KWin must own Fcitx startup on Plasma Wayland so it can pass the
            # input-method socket required by the text-input protocol.
            # Keep using the stable per-user profile path instead of a store path.
            # AUTO GENERATED
            baloofilerc."Basic Settings"."Indexing-Enabled" = false;
            "kded5rc"."Module-device_automounter"."autoload" = true;
            "kdeglobals"."Locale"."BinaryUnitDialect" = 1;
            "kwalletrc"."Wallet"."First Use" = false;
            "kwinrc"."Effect-overview"."BorderActivate" = kwinOverviewBorderActivate;
            "kwinrc"."Tiling/Desktop_1/18e7cb4d-d22c-449f-b945-a7ecd399329c" = {
              padding = kwinTilingPadding;
              tiles = {
                escapeValue = false;
                value =
                  ''{"layoutDirection":"horizontal","tiles":[{"width":0.25},{"width":0.5},{"width":0.25}]}'';
              };
            };
            "kwinrc"."Tiling/Desktop_1/c700d642-0f07-4c0f-8eb5-3db6bbf225b7" = {
              padding = kwinTilingPadding;
              tiles = {
                escapeValue = false;
                value =
                  ''{"layoutDirection":"horizontal","tiles":[{"width":0.25},{"width":0.5},{"width":0.25}]}'';
              };
            };
            "kwinrc"."Xwayland"."Scale" = kwinXwaylandScale;
            "plasma-localerc"."Formats"."LANG" = "zh_CN.UTF-8";
            "plasmarc"."Wallpapers"."usersWallpapers" = "";
          }
          (lib.mkIf useKWinManagedFcitx5 {
            kwinrc.Wayland.InputMethod = {
              value = fcitx5WaylandLauncherDesktop;
              shellExpand = true;
            };
          })
        ];
        dataFile = {

        };
      };

      systemd.user.services.fcitx5-daemon = lib.mkIf useKWinManagedFcitx5 {
        # On Plasma Wayland, KWin's virtual keyboard launcher should be the only
        # automatic startup path for Fcitx. A separate user service can race
        # with it during `nixos-rebuild switch` and leave Plasma bound to the
        # wrong instance.
        Install.WantedBy = lib.mkForce [ ];
        Unit.PartOf = lib.mkForce [ ];
        Unit.After = lib.mkForce [ ];
      };

      home.activation.removeLegacyFcitx5DaemonAutoStart = lib.mkIf useKWinManagedFcitx5 (
        lib.hm.dag.entryAfter [ "linkGeneration" ] ''
          rm -f "$HOME/.config/systemd/user/graphical-session.target.wants/fcitx5-daemon.service"
        ''
      );

      xdg.configFile."autostart/org.fcitx.Fcitx5.desktop" = lib.mkIf useKWinManagedFcitx5 {
        text = ''
          [Desktop Entry]
          Hidden=true
        '';
      };

      systemd.user.services.plasma-startup-config-sync = {
        Unit = {
          Description = "Prepare declarative Plasma startup settings";
          PartOf = [ "graphical-session-pre.target" ];
          Before = [
            "graphical-session.target"
            "plasma-kglobalaccel.service"
            "plasma-kwin_wayland.service"
            "plasma-kcminit.service"
            "plasma-kcminit-phase1.service"
            "plasma-powerdevil.service"
          ];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${plasmaStartupConfigSync}";
        };
        Install.WantedBy = [ "graphical-session-pre.target" ];
      };

      systemd.user.services.plasma-runtime-config-sync = {
        Unit = {
          Description = "Reapply declarative Plasma session settings";
          PartOf = [ "graphical-session.target" ];
          After = [
            "plasma-kcminit.service"
            "plasma-kwin_wayland.service"
            "plasma-plasmashell.service"
            "plasma-powerdevil.service"
          ];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${plasmaRuntimeConfigSync}";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
