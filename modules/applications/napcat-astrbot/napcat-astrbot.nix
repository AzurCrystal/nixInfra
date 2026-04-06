{ ... }:
{
  flake.modules.nixos.napcatAstrbot =
    {
      lib,
      config,
      ...
    }:
    let
      cfg = config.local.napcatAstrbot;
    in
    {
      options.local.napcatAstrbot = with lib; {
        enable = mkEnableOption "napcat-astrbot Docker containers";
        dataPath = mkOption {
          type = types.path;
          default = "/opt/napcat-astrbot";
          description = "Path to store napcat and astrbot data";
        };
        uid = mkOption {
          type = types.int;
          default = 1000;
          description = "UID for napcat container";
        };
        gid = mkOption {
          type = types.int;
          default = 1000;
          description = "GID for napcat container";
        };
        preserveData = mkOption {
          type = types.bool;
          default = true;
          description = "Enable data persistence via preservation";
        };
        shipyard = mkOption {
          type = types.submodule {
            options = {
              enable = mkEnableOption "shipyard container";
              tokenFile = mkOption {
                type = types.nullOr types.path;
                default = null;
                description = "Path to shipyard access token file";
              };
            };
          };
          default = { };
          description = "Shipyard configuration";
        };
        nginx = mkOption {
          type = types.submodule {
            options = {
              enable = mkOption {
                type = types.bool;
                default = false;
                description = "Enable nginx reverse proxy";
              };
              domain = mkOption {
                type = types.submodule {
                  options = {
                    astrbot = mkOption {
                      type = types.nullOr types.str;
                      default = null;
                      description = "Domain for astrbot nginx reverse proxy";
                    };
                    napcat = mkOption {
                      type = types.nullOr types.str;
                      default = null;
                      description = "Domain for napcat nginx reverse proxy";
                    };
                  };
                };
                default = { };
                description = "Domains for nginx reverse proxy";
              };
              dnsProvider = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional ACME DNS provider used when exposing Napcat/AstrBot publicly.";
              };
            };
          };
          default = { };
          description = "Nginx configuration";
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.nginx.enable -> (cfg.nginx.domain.astrbot != null);
            message = "napcatAstrbot: nginx.enable=true requires domain.astrbot to be set";
          }
          {
            assertion = cfg.nginx.enable -> (cfg.nginx.domain.napcat != null);
            message = "napcatAstrbot: nginx.enable=true requires domain.napcat to be set";
          }
        ];

        preservation.preserveAt."/nix/persistence".directories = lib.mkIf cfg.preserveData [
          cfg.dataPath
        ];

        local.reverseProxy.virtualHosts = lib.mkIf cfg.nginx.enable {
          ${cfg.nginx.domain.astrbot} = {
            domain = cfg.nginx.domain.astrbot;
            dnsProvider = cfg.nginx.dnsProvider;
            locations."/" = {
              proxyPass = "http://127.0.0.1:6185";
              proxyWebsockets = true;
              recommendedProxySettings = true;
            };
          };
          ${cfg.nginx.domain.napcat} = {
            domain = cfg.nginx.domain.napcat;
            dnsProvider = cfg.nginx.dnsProvider;
            locations."/" = {
              proxyPass = "http://127.0.0.1:6099";
              proxyWebsockets = true;
              recommendedProxySettings = true;
            };
          };
        };

        # Create directories before containers start
        systemd.services."create-napcat-dirs" = {
          serviceConfig.Type = "oneshot";
          wantedBy = [
            "podman-napcat.service"
            "podman-astrbot.service"
          ];
          script = ''
            mkdir -p ${cfg.dataPath}/data
            mkdir -p ${cfg.dataPath}/napcat/config
            mkdir -p ${cfg.dataPath}/ntqq
            mkdir -p ${cfg.dataPath}/shipyard/bay_data
            mkdir -p ${cfg.dataPath}/shipyard/ship_mnt_data
          '';
        };

        virtualisation.oci-containers.containers = {
          napcat = {
            image = "mlikiowa/napcat-docker:latest";
            autoStart = true;
            environment = {
              NAPCAT_UID = toString cfg.uid;
              NAPCAT_GID = toString cfg.gid;
              MODE = "astrbot";
              TZ = "Asia/Shanghai";
            };
            volumes = [
              "${cfg.dataPath}/data:/AstrBot/data"
              "${cfg.dataPath}/napcat/config:/app/napcat/config"
              "${cfg.dataPath}/ntqq:/app/.config/QQ"
            ];
            # Use host network to avoid NAT conflicts with einat
            extraOptions = [
              "--network=host"
            ];
          };

          astrbot = {
            image = "soulter/astrbot:latest";
            autoStart = true;
            environment = {
              TZ = "Asia/Shanghai";
            };
            volumes = [
              "${cfg.dataPath}/data:/AstrBot/data"
            ];
            # Use host network to avoid NAT conflicts with einat
            extraOptions = [
              "--network=host"
            ];
          };

        }
        // lib.optionalAttrs cfg.shipyard.enable {
          shipyard = {
            image = "soulter/shipyard-bay:latest";
            autoStart = true;
            environment = {
              PORT = "8156";
              DATABASE_URL = "sqlite+aiosqlite:///./data/bay.db";
              MAX_SHIP_NUM = "10";
              BEHAVIOR_AFTER_MAX_SHIP = "reject";
              DOCKER_IMAGE = "soulter/shipyard-ship:latest";
              DOCKER_NETWORK = "napcat-astrbot";
              SHIP_DATA_DIR = "${cfg.dataPath}/shipyard/ship_mnt_data";
              DEFAULT_SHIP_CPUS = "1.0";
              DEFAULT_SHIP_MEMORY = "512m";
            };
            environmentFiles = lib.optionals (cfg.shipyard.tokenFile != null) [
              cfg.shipyard.tokenFile
            ];
            volumes = [
              "${cfg.dataPath}/shipyard/bay_data:/app/data"
              "/var/run/podman/podman.sock:/var/run/docker.sock:ro"
            ];
          };
        };
      };
    };
}
