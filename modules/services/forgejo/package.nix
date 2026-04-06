{ ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      forgejo-mcp = pkgs.callPackage (
        {
          lib,
          buildGoModule,
          fetchFromGitHub,
        }:
        buildGoModule rec {
          pname = "forgejo-mcp";
          version = "2.17.0";

          src = fetchFromGitHub {
            owner = "goern";
            repo = pname;
            rev = "refs/tags/v${version}";
            hash = "sha256-DcpS2467MCFfIVsdYEfd5t6kPjMeLElMQbDyuXI04XE=";
          };

          vendorHash = "sha256-5CV4drUaYKtZ/RoydAatblhsqU8VWYzYByjhcb9KZVY=";

          ldflags = [
            "-X main.Version=v${version}"
            "-s"
            "-w"
          ];

          env.CGO_ENABLED = 0;

          doCheck = false;

          meta = with lib; {
            description = "Forgejo MCP server for repositories, issues, pull requests, and files";
            homepage = "https://codeberg.org/goern/forgejo-mcp";
            license = licenses.mit;
            mainProgram = pname;
            platforms = platforms.unix;
          };
        }
      ) {
        buildGoModule = pkgs.buildGo125Module;
      };
    in
    {
      packages.forgejo-mcp = forgejo-mcp;
    };
}
