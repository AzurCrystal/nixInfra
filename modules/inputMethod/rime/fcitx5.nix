{
  flake.modules.nixos.im =
    { config, ... }:
    let
      identity = config.local.identity;
      userName = identity.username;
      groupName = identity.group;
      fcitxShareDir = "${identity.homeDirectory}/.local/share/fcitx5";
    in
    {
      preservation.preserveAt."/nix/persistence" = {
        users.${userName}.directories = [
          ".local/share/fcitx5/rime"
        ];
      };
      systemd.tmpfiles.settings.preservation = {
        "${fcitxShareDir}".d = {
          user = userName;
          group = groupName;
          mode = "0755";
        };
      };
    };

  flake.modules.homeManager.im =
    { pkgs, ... }:

    {
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5 = {
          fcitx5-with-addons = pkgs.kdePackages.fcitx5-with-addons;
          addons = with pkgs; [
            #kdePackages.fcitx5-qt
            fcitx5-gtk
            fcitx5-lua
            fcitx5-rime
          ];
          settings = {
            inputMethod = {
              "Groups/0" = {
                Name = "Default";
                "Default Layout" = "us";
                DefaultIM = "rime";
              };
              "Groups/0/Item/0".Name = "keyboard-us";
              "Groups/0/Item/1".Name = "rime";
            };
            globalOptions = {
              Behavior = {
                ShareInputState = "All";
              };
            };
            addons = {
              classicui = {
                globalSection = {
                  Theme = "simple-dark";
                  Font = "Sans Serif 12";
                  MenuFont = "Serif 12";
                  TrayFont = "Serif 12";
                };
              };
              rime = {
                globalSection = {
                  PreeditMode = "Composing text";
                  InputState = "All";
                  PreeditCursorPositionAtBeginning = "True";
                  SwitchInputMethodBehavior = "Commit raw input";
                };
              };
            };
          };
          themes = {
            simple-dark = {
              theme = ./theme.conf;
              panelImage = ./panel.svg;
            };
          };
          waylandFrontend = true;
        };
      };
    };

}
