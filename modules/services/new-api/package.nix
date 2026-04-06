{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      new-api = pkgs.callPackage (
        {
          lib,
          stdenv,
          stdenvNoCC,
          buildGoModule,
          fetchFromGitHub,
          bun,
          nodejs,
          writableTmpDirAsHomeHook,
        }:

        let
          pname = "new-api";
          version = "0.11.9-alpha.1";

          src = fetchFromGitHub {
            owner = "QuantumNous";
            repo = pname;
            rev = "v${version}";
            hash = "sha256-dyDENVnWovJoU5uOjaGtz/fQxm+0Mzprl7Y8H0XH3V0=";
          };

          nodeModules = stdenv.mkDerivation {
            pname = "${pname}-node-modules";
            inherit version src;

            sourceRoot = "${src.name}/web";

            nativeBuildInputs = [
              bun
              nodejs
              writableTmpDirAsHomeHook
            ];

            dontConfigure = true;
            dontFixup = true;

            buildPhase = ''
              runHook preBuild

              bun install --allow-scripts --no-progress

              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              mkdir -p $out
              cp -r node_modules $out/node_modules

              runHook postInstall
            '';

            outputHashMode = "recursive";
            outputHashAlgo = "sha256";
            outputHash = "sha256-bPj849m8tQDXmblPoR2RQNt3QxL8v9ktDM3xvvE8Lrs=";
          };

          frontend = stdenvNoCC.mkDerivation {
            pname = "${pname}-frontend";
            inherit version src;

            sourceRoot = "${src.name}/web";

            nativeBuildInputs = [
              bun
              nodejs
              writableTmpDirAsHomeHook
            ];

            dontConfigure = true;

            buildPhase = ''
              runHook preBuild

              cp -r ${nodeModules}/node_modules .
              chmod -R +w node_modules
              patchShebangs --build node_modules

              export VITE_REACT_APP_VERSION=v${version}
              bun run build

              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              mkdir -p $out
              cp -r dist $out/dist

              runHook postInstall
            '';
          };
        in
        buildGoModule {
          inherit pname version src;

          vendorHash = "sha256-QDmHgOw16omS+AVistEbbyYK+L37yGtnXTpBlJmeO24=";

          env.CGO_ENABLED = 0;

          postPatch = ''
            substituteInPlace setting/system_setting/system_setting_old.go \
              --replace-fail 'package system_setting' 'package system_setting

        import "os"' \
              --replace-fail 'var ServerAddress = "http://localhost:3000"' 'var ServerAddress = getServerAddressDefault()

        func getServerAddressDefault() string {
          if value := os.Getenv("SERVER_ADDRESS"); value != "" {
            return value
          }
          return "http://localhost:3000"
        }'
          '';

          preBuild = ''
            rm -rf web/dist
            mkdir -p web
            cp -r ${frontend}/dist web/dist
          '';

          ldflags = [
            "-X github.com/QuantumNous/new-api/common.Version=v${version}"
            "-s"
            "-w"
          ];

          doCheck = false;

          meta = with lib; {
            description = "Next-generation LLM gateway and AI asset management system";
            homepage = "https://github.com/QuantumNous/new-api";
            license = licenses.agpl3Only;
            mainProgram = pname;
            platforms = platforms.linux;
          };
        }
      ) {
        buildGoModule = pkgs.buildGo125Module;
      };
    in
    {
      packages.new-api = new-api;
    };
}
