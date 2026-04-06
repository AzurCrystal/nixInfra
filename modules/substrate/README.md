# Substrate

This directory contains the system substrate for this repository.

It is not a reusable general-purpose module collection. It contains the baseline pieces that this flake depends on to build and operate the author's NixOS systems.

The layout follows responsibility rather than feature area. `nixos/` holds the NixOS baseline, including system, startup, persistence, and identity-related modules. `home-manager/` holds the home environment baseline, split into core, desktop, and tools modules. `systems/` holds architecture-specific glue.

These modules are intended to be composed by the flake entrypoints and the host profiles in the parent tree.
