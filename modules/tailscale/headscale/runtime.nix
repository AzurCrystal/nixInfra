{
  flake.modules.nixos.headscale =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.headscale;
    in
    {
      config = {
        assertions = [
          {
            assertion = cfg.publicDomain != null;
            message = "local.headscale.publicDomain must be set when using the headscale feature.";
          }
        ];

        services.headscale = {
          enable = true;
          address = "0.0.0.0";
          port = 8081;
          settings = {
            dns = {
              magic_dns = false;
              override_local_dns = false;
            };
            database = {
              type = "sqlite3";
              path = "/var/lib/headscale/db.sqlite3";
            };
            policy.mode = "database";
            derp = {
              server = {
                enabled = true;
                stun_listen_addr = "0.0.0.0:3478";
                private_key_path = "/var/lib/headscale/derp_server_private.key";
                region_id = 999;
                region_code = "headscale";
                region_name = "Headscale Embedded DERP";
                verify_clients = true;
              };
              urls = [ ];
            };
          };
        };

        networking.firewall.allowedTCPPorts = [ 3478 ];
        networking.firewall.allowedUDPPorts = [ 3478 ];

        preservation.preserveAt = {
          "/nix/persistence" = {
            directories = [
              "/var/lib/headscale"
            ];
          };
        };
      };
    };
}
