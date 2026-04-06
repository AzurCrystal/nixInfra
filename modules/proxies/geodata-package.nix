{ inputs, ... }:
{
  flake-file.inputs = {
    v2ray-rules-dat = {
      url = "github:Loyalsoldier/v2ray-rules-dat/release";
      flake = false;
    };
  };

  perSystem =
    {
      pkgs,
      ...
    }:
    {
      packages = {
        v2dat-geoip = pkgs.callPackage (
          {
            stdenvNoCC,
            v2ray-rules-dat,
          }:
          stdenvNoCC.mkDerivation {
            pname = "v2dat-geoip";
            version = "latest";

            src = v2ray-rules-dat;

            installPhase = ''
              runHook preInstall
              install -Dm444 -t "$out/share/v2ray" geoip.dat
              runHook postInstall
            '';
          }
        ) {
          v2ray-rules-dat = inputs.v2ray-rules-dat;
        };

        v2dat-geosite = pkgs.callPackage (
          {
            stdenvNoCC,
            v2ray-rules-dat,
          }:
          stdenvNoCC.mkDerivation {
            pname = "v2dat-geosite";
            version = "latest";

            src = v2ray-rules-dat;

            installPhase = ''
              runHook preInstall
              install -Dm444 -t "$out/share/v2ray" geosite.dat
              runHook postInstall
            '';
          }
        ) {
          v2ray-rules-dat = inputs.v2ray-rules-dat;
        };

        mosdns-geosite = pkgs.callPackage (
          {
            stdenvNoCC,
            v2ray-rules-dat,
            v2dat,
          }:
          stdenvNoCC.mkDerivation {
            pname = "v2ray-geosite";
            version = "latest";

            src = v2ray-rules-dat;

            nativeBuildInputs = [ v2dat ];

            installPhase = ''
              runHook preInstall
              mkdir $out
              v2dat unpack geosite -o $out geosite.dat
              v2dat unpack geosite -f steam@cn -o $out geosite.dat
              v2dat unpack geosite -f category-games@cn -o $out geosite.dat
              runHook postInstall
            '';
          }
        ) {
          v2ray-rules-dat = inputs.v2ray-rules-dat;
          v2dat = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.v2dat;
        };
      };
    };
}
