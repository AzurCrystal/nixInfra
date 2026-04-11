{ inputs, lib, ... }:
{
  flake-file.inputs.rime-ice-src = {
    url = "github:iDvel/rime-ice";
    flake = false;
  };

  perSystem =
    { pkgs, ... }:
    let
      filteredSource = lib.cleanSourceWith {
        src = inputs.rime-ice-src;
        filter =
          path: type:
          let
            relativePath = lib.removePrefix "${toString inputs.rime-ice-src}/" (toString path);
          in
          !(relativePath == ".github"
            || lib.hasPrefix ".github/" relativePath
            || relativePath == "README.md"
            || relativePath == "LICENSE"
            || relativePath == "go.work");
      };

      rimeIce = pkgs.stdenvNoCC.mkDerivation {
        pname = "rime-ice";
        version = inputs.rime-ice-src.shortRev or "upstream";

        src = filteredSource;

        installPhase = ''
          runHook preInstall

          mkdir -p "$out/share/rime-data"
          cp -r ./. "$out/share/rime-data/"

          runHook postInstall
        '';

        meta = with lib; {
          description = "Upstream rime-ice data packaged directly from the repository source";
          homepage = "https://github.com/iDvel/rime-ice";
          license = licenses.gpl3Only;
          platforms = platforms.all;
        };
      };
    in
    {
      packages.rime-ice = rimeIce;
    };
}
