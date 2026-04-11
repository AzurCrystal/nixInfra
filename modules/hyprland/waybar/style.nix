{ ... }:

{
  flake.modules.homeManager.hyprland =
    {
      osConfig,
      ...
    }:
    let
      fixedWidthFont = osConfig.local.theme.fonts.fixedWidth;
      waybarFontFamily =
        if fixedWidthFont.family == "Monospace" then
          "\"Hack Nerd Font Mono\", \"LXGW Wenkai Mono\", \"Noto Color Emoji\", monospace"
        else
          "\"${fixedWidthFont.family}\", \"Hack Nerd Font Mono\", \"LXGW Wenkai Mono\", \"Noto Color Emoji\", monospace";
      waybarFontSize = 12;
      waybarStatusFontSize = 14;
      waybarWorkspaceFontSize = 24;
    in
    {
      programs.waybar.style = ''
        * {
          border: none;
          border-radius: 0;
          font-family: ${waybarFontFamily};
          font-size: ${builtins.toString waybarFontSize}px;
          min-height: 0;
        }

        window#waybar {
          background: rgba(30, 30, 46, 0.92);
          color: #cdd6f4;
        }

        #workspaces button {
          padding: 0 5px;
          color: #bac2de;
          min-width: 0;
        }

        #workspaces .workspace-label {
          font-family: ${waybarFontFamily};
          font-size: ${builtins.toString waybarWorkspaceFontSize}px;
        }

        #workspaces button.active {
          background: #313244;
          color: #89b4fa;
        }

        #window {
          font-family: ${waybarFontFamily};
          font-size: ${builtins.toString waybarFontSize}px;
        }

        #window,
        #mpris,
        #cpu,
        #memory,
        #temperature,
        #custom-netrate,
        #wireplumber,
        #clock,
        #tray {
          margin: 0 6px;
          padding: 0 8px;
        }

        #mpris {
          color: #a6e3a1;
        }

        #mpris,
        #cpu,
        #memory,
        #temperature,
        #custom-netrate,
        #wireplumber,
        #tray {
          font-size: ${builtins.toString waybarStatusFontSize}px;
        }

        #mpris.paused,
        #custom-netrate.disconnected {
          color: #f9e2af;
        }

        #cpu.critical,
        #memory.critical,
        #temperature.critical,
        #wireplumber.muted {
          color: #f38ba8;
        }

        #cpu.warning,
        #memory.warning,
        #temperature.warning {
          color: #fab387;
        }
      '';
    };
}
