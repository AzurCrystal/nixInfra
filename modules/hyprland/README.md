# Hyprland Module Layout

This directory contains the repository-local Hyprland feature for the desktop
preset. It is not a single upstream package wrapper; it is the public module
surface for:

- NixOS-side Hyprland system wiring
- Home Manager-side compositor/session configuration
- Hyprland-adjacent session programs and services
- Waybar configuration and helper scripts

The repository uses `import-tree` at the top level, so every normal `.nix` file
under `modules/` is discovered automatically. Multiple files in this directory
intentionally extend the same `flake.modules.nixos.hyprland` or
`flake.modules.homeManager.hyprland` aspect. That is the design here, not an
accident.

## Directory Tree

```text
modules/hyprland/
├── README.md
├── input.nix
├── nixos.nix
├── greetd.nix
├── session.nix
├── keybinds.nix
├── rules.nix
├── services.nix
├── packages.nix
├── background.jpg
├── rofi/
│   └── dracula.rasi
├── programs/
│   ├── README.md
│   ├── rofi.nix
│   ├── hyprlock.nix
│   └── hyprshot.nix
└── waybar/
    ├── settings.nix
    ├── style.nix
    └── net-rate.sh
```

## Responsibilities

- `input.nix`
  Declares Hyprland-related flake inputs, currently `hyprland-contrib`.

- `nixos.nix`
  Owns the base NixOS-side Hyprland feature wiring: `programs.hyprland`,
  Bluetooth/GVFS assumptions, and PAM support for `hyprlock`.

- `greetd.nix`
  Owns the login/session-entry path into Hyprland via `greetd` and `regreet`.
  Keep display-manager concerns here rather than mixing them back into the main
  Hyprland session files.

- `session.nix`
  Owns compositor-core Home Manager settings that are not primarily about
  keybindings or matching rules: monitor layout, input defaults, decoration,
  gaps, and other base Hyprland settings.

- `keybinds.nix`
  Owns `bind`, `binde`, `bindl`, and `bindm`. If a change is primarily about
  interactive keyboard or pointer behavior, it belongs here.

- `rules.nix`
  Owns window/layer matching rules such as IM floating behavior and rofi layer
  rules. If a change is about matching classes, titles, or content types, it
  belongs here.

- `services.nix`
  Owns long-running Home Manager services and desktop applets around the
  Hyprland session: `hypridle`, `hyprpaper`, `mako`, `cliphist`,
  `network-manager-applet`, and related session-side daemons.

- `packages.nix`
  Owns Home Manager package additions that exist to support this Hyprland
  experience, including `hyprland-contrib` utilities and nearby desktop tools.

- `programs/`
  Owns user-session frontends that are Hyprland-adjacent but not compositor-core
  settings:
  `rofi`, `hyprlock`, and `hyprshot`.

- `waybar/`
  Owns the public Waybar configuration for this desktop:
  module settings, CSS, and helper scripts such as `net-rate.sh`.

- `rofi/dracula.rasi`
  Theme asset for the rofi module. Assets that are specific to one program can
  live alongside that program's module under a small subdirectory.

- `background.jpg`
  Session wallpaper asset used by the Hyprland stack.

## Public vs Private Boundary

This directory is the public Hyprland module surface. Do not put machine-private
location data, API keys, or per-user secrets here.

In the current setup, private weather configuration is intentionally injected
from the private inventory side rather than from `modules/hyprland/`:

- private NixOS-side secret registration lives under `private/nixos/`
- private Home Manager-side weather module lives under `private/homeManager/`

Keep that split. Public Hyprland modules should expose reusable desktop
structure; private overlays should carry location- or secret-bearing details.

## When To Split Further

Split a file again when one of these becomes true:

- it starts carrying more than one primary responsibility
- changing one concern requires reading through unrelated logic
- the filename no longer predicts what a maintainer will find inside

Keep the current repository convention:

- prefer several normal `.nix` files that continue extending the same aspect
- prefer short names inside a directory over long flat filenames
- avoid helper-only indirection unless the file is truly not a module fragment

## Maintenance Rule Of Thumb

When editing this area, decide first which boundary the change belongs to:

- compositor behavior -> `session.nix`
- keys and mouse bindings -> `keybinds.nix`
- matching and floating rules -> `rules.nix`
- session daemons/applets -> `services.nix`
- session programs -> `programs/`
- bar layout/style/scripts -> `waybar/`
- login manager path -> `greetd.nix`
- system-side Hyprland base enablement -> `nixos.nix`

If a change does not fit one of those buckets cleanly, that is a signal to
reconsider the design before adding more code.
