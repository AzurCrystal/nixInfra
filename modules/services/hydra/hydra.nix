{ ... }:
{
  flake.modules.nixos.hydra =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.hydra;
      forgejoHost = config.local.infra.publicServices.forgejoHost;
    in
    {
      options.local.hydra = with lib; {
        publicDomain = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional public domain used to expose Hydra through the local reverse proxy.";
        };

        dnsProvider = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional ACME DNS provider used when exposing Hydra publicly.";
        };

        notificationSender = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional sender address for Hydra notifications. Defaults to a repository-local address when unset.";
        };
      };

      config = lib.mkMerge [
        {
          services.hydra = {
            enable = true;
            listenHost = "localhost";
            port = 8085;
            useSubstitutes = true;
          };

          nix = {
            settings.allowed-uris = [
              "github:"
              "git+https://github.com/"
              "git+ssh://github.com/"
              "git+https://${forgejoHost}/"
              "git+ssh://${forgejoHost}/"
            ];
            buildMachines = [
              {
                hostName = "localhost";
                protocol = null;
                system = "x86_64-linux";
                supportedFeatures = [
                  "kvm"
                  "nixos-test"
                  "big-parallel"
                  "benchmark"
                ];
                maxJobs = 8;
              }
            ];

          };
          preservation.preserveAt = {
            "/nix/persistence" = {
              directories = [
                "/var/lib/hydra"
              ];
            };
          };
        }
        (lib.mkIf (cfg.publicDomain != null) {
          services.hydra = {
            hydraURL = lib.mkDefault "https://${cfg.publicDomain}";
            notificationSender = lib.mkDefault (
              if cfg.notificationSender != null then cfg.notificationSender else "hydra@${config.local.infra.primaryDomain}"
            );
          };

          local.reverseProxy.virtualHosts.hydra = {
            domain = cfg.publicDomain;
            dnsProvider = cfg.dnsProvider;
            locations."/" = {
              proxyPass = "http://localhost:${toString config.services.hydra.port}";
              recommendedProxySettings = true;
            };
          };
        })
      ];
    };
}
