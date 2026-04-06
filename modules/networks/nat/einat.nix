{ inputs, ... }:
{
  flake-file.inputs = {
    einat = {
      url = "github:EHfive/einat-ebpf";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
        systems.follows = "systems";
      };
    };
  };

  flake.modules.nixos.nat =
    { ... }:
    {
      imports = [
        inputs.einat.nixosModules.default
      ];

      services.einat = {
        enable = true;
      };
    };
}
