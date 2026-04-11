{ inputs, ... }:
{

  flake-file.inputs = {
    gsd-2-nix = {
      url = "github:AzurCrystal/gsd-2-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
  };

  flake.modules.nixos.gsd =
    { ... }:
    {
      imports = [
        inputs."gsd-2-nix".nixosModules.gsd
      ];
    };

  flake.modules.homeManager.gsd = inputs."gsd-2-nix".homeManagerModules.gsd;
}
