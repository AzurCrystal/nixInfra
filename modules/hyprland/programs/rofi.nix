{ ... }:

{
  flake.modules.homeManager.hyprland =
    {
      lib,
      pkgs,
      ...
    }:
    {
      programs.rofi = {
        enable = true;
        package = pkgs.rofi;
        terminal = "${lib.getExe pkgs.alacritty}";
        font = "Hack Nerd Font Mono 14";
        theme = ../rofi/dracula.rasi;
        modes = [
          "drun"
          "run"
          "filebrowser"
          "window"
        ];
        extraConfig = {
          display-drun = "Apps";
          display-run = "Run";
          display-filebrowser = "Files";
          display-window = "Windows";
          drun-display-format = "{name}";
          window-format = "{w} · {c} · {t}";
          icon-theme = "Dracula";
          modi = "drun,run,filebrowser,window";
          show-icons = true;
          disable-history = false;
        };
      };
    };
}
