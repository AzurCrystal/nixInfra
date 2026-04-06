{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      bmadMethod = pkgs.callPackage (
        {
          lib,
          buildNpmPackage,
          fetchFromGitHub,
          gitMinimal,
          makeWrapper,
          nodejs_20,
        }:
        buildNpmPackage rec {
          pname = "bmad-method";
          version = "6.2.2";

          src = fetchFromGitHub {
            owner = "bmad-code-org";
            repo = "BMAD-METHOD";
            rev = "v${version}";
            hash = "sha256-Mehg+QMPZj5SqZIRn87xzlJ2wtExAn5566A1x2gL5Wk=";
          };

          npmDepsHash = "sha256-PnZNGD+LfbE6kqfiom5ClLtNVL7GVYnVjtrCvlY5JAk=";
          nodejs = nodejs_20;

          nativeBuildInputs = [ makeWrapper ];

          dontNpmBuild = true;
          npmPackFlags = [ "--ignore-scripts" ];

          postFixup =
            let
              runtimePath = lib.makeBinPath [
                gitMinimal
                nodejs_20
              ];
            in
            ''
              wrapProgram "$out/bin/bmad" \
                --prefix PATH : "${runtimePath}"

              wrapProgram "$out/bin/bmad-method" \
                --prefix PATH : "${runtimePath}"
            '';

          meta = with lib; {
            description = "AI-driven agile development framework CLI";
            homepage = "https://github.com/bmad-code-org/BMAD-METHOD";
            license = licenses.mit;
            mainProgram = "bmad-method";
            platforms = platforms.all;
          };
        }
      ) { };
    in
    {
      packages."bmad-method" = bmadMethod;
    };
}
