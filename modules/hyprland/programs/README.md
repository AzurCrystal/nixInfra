# Hyprland Programs

This directory contains Home Manager program modules that are part of the
Hyprland desktop experience but are not compositor-core settings.

Use these files for user-session frontends and tools:

- `rofi.nix`: launcher and window/file switcher configuration
- `hyprlock.nix`: lock-screen UI and unlock prompt styling
- `hyprshot.nix`: screenshot tool enablement

Keep these boundaries in mind:

- `session.nix` is for compositor behavior such as monitors, input, layout, and
  base Hyprland settings.
- `keybinds.nix` is for interactive key and pointer bindings.
- `rules.nix` is for window and layer matching rules.
- `services.nix` is for long-running session services and desktop applets.
- `waybar/` is for the bar UI, styling, and helper scripts.

If a file starts growing multiple unrelated concerns, split it again rather than
recreating a new monolithic `programs.nix`.
