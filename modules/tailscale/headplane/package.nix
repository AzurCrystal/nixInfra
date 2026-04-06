{ inputs, ... }:
{
  flake-file.inputs = {
    headplane = {
      url = "github:tale/headplane";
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
    {
      packages = rec {
        headplane-ssh-wasm = inputs'.headplane.packages.headplane-ssh-wasm;
        headplane-agent = inputs'.headplane.packages.headplane-agent;
        headplane-nixos-docs = inputs'.headplane.packages.headplane-nixos-docs;
        headplane = pkgs.callPackage (
          {
            fetchPnpmDeps,
            git,
            headplane-ssh-wasm,
            lib,
            makeWrapper,
            nodejs_24,
            pnpmConfigHook,
            pnpm_10,
            stdenv,
            src,
          }:

          let
            pkg = builtins.fromJSON (builtins.readFile "${src}/package.json");
            pname = pkg.name;
            version = pkg.version;
            pnpm = pnpm_10;
          in
          stdenv.mkDerivation (finalAttrs: {
            inherit
              pname
              version
              src
              ;

            nativeBuildInputs = [
              makeWrapper
              nodejs_24
              pnpm
              pnpmConfigHook
              git
            ];

            dontCheckForBrokenSymlinks = true;

            pnpmDeps = fetchPnpmDeps {
              inherit (finalAttrs)
                pname
                version
                src
                ;
              inherit pnpm;
              fetcherVersion = 3;
              hash = "sha256-1wOEuqhZY6SAEsAiassawyu695ltUr72sUZunmf8oyg=";
            };

            buildPhase = ''
              runHook preBuild
              cp ${headplane-ssh-wasm}/hp_ssh.wasm app/hp_ssh.wasm
              cp ${headplane-ssh-wasm}/wasm_exec.js app/wasm_exec.js
              pnpm react-router build
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              mkdir -p $out/{bin,share/headplane}
              cp -r build $out/share/headplane/
              cp -r drizzle $out/share/headplane/
              sed -i "s;$PWD;../..;" $out/share/headplane/build/server/index.js
              makeWrapper ${lib.getExe nodejs_24} $out/bin/headplane \
                --chdir $out/share/headplane \
                --add-flags $out/share/headplane/build/server/index.js
              runHook postInstall
            '';
          })
        ) {
          inherit
            headplane-ssh-wasm
            ;
          src = inputs.headplane;
        };
      };
    };
}
