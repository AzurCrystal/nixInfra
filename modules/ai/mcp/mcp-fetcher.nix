{ ... }:
{
  flake.modules.nixos.mcp =
    { ... }:
    {
      virtualisation.oci-containers.containers.fetcher-mcp = {
        image = "ghcr.io/jae-jae/fetcher-mcp:latest";
        autoStart = true;

        environment = {
          NODE_ENV = "production";
        };

        volumes = [
          "/tmp:/tmp"
        ];

        extraOptions = [
          "--network=host"
          "--health-cmd=wget --spider -q http://localhost:3000"
          "--health-interval=30s"
          "--health-timeout=10s"
          "--health-retries=3"
        ];
      };

    };
}
