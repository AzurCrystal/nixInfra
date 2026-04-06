{ inputs, ... }:
{
  flake.modules.nixos.planarally =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.planarally;
    in
    {
      imports = [
        inputs.self.modules.nixos.podman
      ];

      options.local.services.planarally = with lib; {
        enable = mkEnableOption "PlanarAlly";

        image = mkOption {
          type = types.str;
          default = "kruptein/planarally:latest";
          description = "Container image used for PlanarAlly.";
        };

        port = mkOption {
          type = types.port;
          default = 8000;
          description = "Local port exposed by the PlanarAlly container.";
        };

        dataVolumes = mkOption {
          type = types.listOf types.str;
          default = [
            "planarally-data:/planarally/data/"
            "planarally-assets:/planarally/static/assets/"
            "planarally-mods:/planarally/static/mods/"
          ];
          description = "Container volumes mounted into the PlanarAlly container.";
        };

        extraOptions = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Additional OCI container options passed to the PlanarAlly container.";
        };

        nginx = mkOption {
          default = { };
          description = "Optional reverse proxy settings for PlanarAlly.";
          type = types.submodule {
            options = {
              enable = mkEnableOption "reverse proxy for PlanarAlly";

              domain = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Primary public domain used to expose PlanarAlly.";
              };

              dnsProvider = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional ACME DNS provider used when exposing PlanarAlly publicly.";
              };
            };
          };
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = !cfg.nginx.enable || cfg.nginx.domain != null;
            message = "local.services.planarally.nginx.enable=true requires local.services.planarally.nginx.domain to be set.";
          }
        ];

        virtualisation.oci-containers.containers.planarally = {
          image = cfg.image;
          volumes = cfg.dataVolumes;
          ports = [
            "${toString cfg.port}:8000"
          ];
          extraOptions = cfg.extraOptions;
        };

        local.reverseProxy.virtualHosts = lib.mkIf cfg.nginx.enable {
          planarally = {
            domain = cfg.nginx.domain;
            dnsProvider = cfg.nginx.dnsProvider;
            locations."/" = {
              proxyPass = "http://localhost:${toString cfg.port}";
              proxyWebsockets = true;
              recommendedProxySettings = false;
            };
            locations."/socket.io/" = {
              proxyPass = "http://localhost:${toString cfg.port}/socket.io/";
              proxyWebsockets = true;
              recommendedProxySettings = false;
            };
          };
        };
      };
    };
}
