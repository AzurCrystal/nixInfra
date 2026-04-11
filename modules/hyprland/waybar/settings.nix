{ ... }:

{
  flake.modules.homeManager.hyprland =
    {
      lib,
      pkgs,
      ...
    }:
    let
      workspaceIcons = {
        "1" = "";
        "2" = "󰖟";
        "3" = "";
        "4" = "󱢧";
        "5" = "";
        "6" = "󰏆";
        "7" = "";
        "8" = "";
        "9" = "";
        "10" = "󰀲";
        default = "";
      };
      waybarNetRate = pkgs.writeShellApplication {
        name = "waybar-net-rate";
        runtimeInputs = with pkgs; [
          coreutils
          gawk
          iproute2
        ];
        text = builtins.readFile ./net-rate.sh;
      };
    in
    {
      programs.waybar = {
        enable = true;
        systemd.enable = true;
        settings.mainBar = {
          layer = "top";
          position = "top";
          height = 32;
          spacing = 8;
          modules-left = [
            "hyprland/workspaces"
          ];
          modules-center = [
            "hyprland/window"
          ];
          modules-right = [
            "mpris"
            "cpu"
            "memory"
            "temperature"
            "custom/netrate"
            "wireplumber"
            "clock"
            "tray"
          ];

          "hyprland/workspaces" = {
            all-outputs = false;
            disable-scroll = true;
            format = "{icon}";
            format-icons = workspaceIcons;
            sort-by = "number";
          };

          "hyprland/window" = {
            max-length = 80;
            separate-outputs = true;
          };

          mpris = {
            format = "{player_icon} {dynamic}";
            format-paused = "{status_icon} <i>{dynamic}</i>";
            format-stopped = "";
            dynamic-order = [
              "title"
              "artist"
            ];
            dynamic-separator = " - ";
            dynamic-len = 36;
            title-len = 24;
            artist-len = 16;
            max-length = 48;
            player-icons = {
              default = "󰝚";
              firefox = "󰈹";
              mpv = "󰐹";
            };
            status-icons = {
              paused = "󰏤";
              playing = "󰐊";
              stopped = "󰓛";
            };
          };

          cpu = {
            interval = 5;
            format = " {usage}%";
            states = {
              warning = 70;
              critical = 90;
            };
          };

          memory = {
            interval = 10;
            format = "󰍛 {percentage}%";
            states = {
              warning = 80;
              critical = 90;
            };
          };

          temperature = {
            interval = 10;
            format = " {temperatureC}C";
            format-warning = " {temperatureC}C";
            format-critical = " {temperatureC}C";
            warning-threshold = 70;
            critical-threshold = 80;
            tooltip-format = "{temperatureC}C";
          };

          "custom/netrate" = {
            exec = lib.getExe waybarNetRate;
            return-type = "json";
            interval = 2;
          };

          wireplumber = {
            format = "{icon} {volume}%";
            format-muted = "󰖁";
            format-icons = [
              ""
              ""
              ""
            ];
            on-click = "pavucontrol";
            scroll-step = 5;
            tooltip-format = "{node_name}";
          };

          clock = {
            interval = 1;
            format = "{:%Y/%m/%d %a %H:%M:%S}";
            tooltip-format = "<tt>{calendar}</tt>";
          };

          tray = {
            spacing = 10;
          };
        };
      };
    };
}
