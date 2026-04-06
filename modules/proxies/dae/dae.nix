{ inputs, ... }:
{
  flake-file.inputs = {
    daeuniverse = {
      url = "github:daeuniverse/flake.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  flake.modules.nixos.dae =
    { pkgs, lib, ... }:
    {
      imports = with inputs; [
        daeuniverse.nixosModules.dae
        daeuniverse.nixosModules.daed
      ];

      services.dae = {
        enable = true;
        package = inputs.daeuniverse.packages.${pkgs.stdenv.hostPlatform.system}.dae-unstable;
        assets = lib.mkForce [
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.v2dat-geosite
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.v2dat-geoip
        ];
      };
    };
}
