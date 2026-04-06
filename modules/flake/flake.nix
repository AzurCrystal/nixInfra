{ inputs, ... }:
{
  flake-file.inputs.self.submodules = true;

  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  systems = import inputs.systems;

  flake-file.inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
  };

}
