{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    {
      packages.v2bx = pkgs.callPackage (
        {
          lib,
          buildGoModule,
          fetchFromGitHub,
        }:
        buildGoModule rec {
          pname = "v2bx";
          version = "0.4.1";

          src = fetchFromGitHub {
            owner = "wyx2685";
            repo = pname;
            rev = "refs/tags/v${version}";
            sha256 = "sha256-iPPDQF/mrs5z0oOaewnVV5HE8QzN/lXSBWweh+lgysk=";
          };

          ldflags = [
            "-X 'github.com/InazumaV/V2bX/cmd.version=${version}'"
            "-s"
            "-w"
          ];
          vendorHash = "sha256-E5Q5AqhoSM2oODUt8S2pjekssb2bkdWj/73nqxzV230=";

          tags = [
            "sing"
            "xray"
            "hysteria2"
            "with_quic"
            "with_grpc"
            "with_utls"
            "with_wireguard"
            "with_acme"
            "with_gvisor"
          ];

          env.CGO_ENABLED = 0;
          doCheck = false;

          meta = with lib; {
            description = "A V2board node server based on multi core, modified from XrayR.";
            homepage = "https://github.com/wyx2685/v2bx";
            license = licenses.mpl20;
          };
        }
      ) {
        buildGoModule = pkgs.buildGo125Module;
      };
    };
}
