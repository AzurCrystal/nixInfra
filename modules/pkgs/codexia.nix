{ ... }:
{
  flake-file.inputs = {
    bun2nix = {
      url = "github:nix-community/bun2nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  perSystem =
    {
      pkgs,
      inputs',
      ...
    }:
    let
      cargoTauriHelperDir = "${pkgs.path}/pkgs/by-name/ca/cargo-tauri";
      cargoTauri210 = pkgs.callPackage ./cargo-tauri-2_10/package.expr {
        inherit cargoTauriHelperDir;
      };
      codexia = pkgs.callPackage ./codexia/package.expr {
        bun2nix = inputs'.bun2nix.packages.default;
        cargo-tauri = cargoTauri210;
      };
    in
    {
      packages.codexia = codexia;
    };
}
