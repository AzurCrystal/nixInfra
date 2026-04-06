{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      cargoTauriHelperDir = "${pkgs.path}/pkgs/by-name/ca/cargo-tauri";
      cargoTauri210 = pkgs.callPackage ./cargo-tauri-2_10/package.expr {
        inherit cargoTauriHelperDir;
      };
    in
    {
      packages."cargo-tauri-2_10" = cargoTauri210;
    };
}
