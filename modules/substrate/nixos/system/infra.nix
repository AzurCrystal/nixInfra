{ lib, ... }:
let
  mkRouterSegmentOption =
    { description }:
    with lib;
    mkOption {
      description = description;
      type = types.submodule {
        options = {
          gatewayV4 = mkOption {
            type = types.str;
            description = "IPv4 gateway address for this router segment.";
          };

          gatewayV4Cidr = mkOption {
            type = types.str;
            description = "IPv4 gateway CIDR bound on this router segment.";
          };

          subnetV4 = mkOption {
            type = types.str;
            description = "IPv4 subnet CIDR for this router segment.";
          };

          poolV4 = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional DHCP pool range for this router segment.";
          };

          reservationV4 = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional statically reserved IPv4 address for this router segment.";
          };
        };
      };
    };
in
{
  flake.modules.nixos.infra =
    { config, ... }:
    {
      options.local.infra = with lib; {
        primaryDomain = mkOption {
          type = types.str;
          description = "Primary public domain used by this repository's core infrastructure.";
        };

        domains = {
          wikiZone = mkOption {
            type = types.str;
            description = "Private secondary domain used for the wiki/public edge site.";
          };

          intlZone = mkOption {
            type = types.str;
            description = "Private secondary domain used for the international/personal address space.";
          };
        };

        publicNodes = {
          aliyun = {
            ipv4 = mkOption {
              type = types.str;
              description = "Public IPv4 address of the aliyun node.";
            };
          };

          greencloud = {
            ipv4 = mkOption {
              type = types.str;
              description = "Public IPv4 address of the greencloud node.";
            };

            gatewayIpv4 = mkOption {
              type = types.str;
              description = "Default public IPv4 gateway address used by the greencloud node.";
            };
          };
        };

        publicServices = {
          forgejoHost = mkOption {
            type = types.str;
            default = "git.${config.local.infra.primaryDomain}";
            description = "Public hostname used to expose Forgejo.";
          };

          headplaneHost = mkOption {
            type = types.str;
            default = "hp.${config.local.infra.primaryDomain}";
            description = "Public hostname used to expose Headplane.";
          };

          planarallyHost = mkOption {
            type = types.str;
            default = "planarally.${config.local.infra.primaryDomain}";
            description = "Public hostname used to expose PlanarAlly.";
          };

          wikiHost = mkOption {
            type = types.str;
            default = "wiki.${config.local.infra.domains.wikiZone}";
            description = "Public hostname used to expose the greencloud-hosted wiki.";
          };
        };

        hostPubkeys = {
          main = mkOption {
            type = types.str;
            description = "Vaultix host public key for the main machine.";
          };

          router = mkOption {
            type = types.str;
            description = "Vaultix host public key for the router machine.";
          };

          aliyun = mkOption {
            type = types.str;
            description = "Vaultix host public key for the aliyun machine.";
          };

          greencloud = mkOption {
            type = types.str;
            description = "Vaultix host public key for the greencloud machine.";
          };
        };

        routerAddrs = {
          lanSupernetV4 = mkOption {
            type = types.str;
            description = "Aggregate IPv4 supernet covering the router-managed LAN segments.";
          };

          tailnetClientV4 = mkOption {
            type = types.str;
            description = "Tailnet client IPv4 range allowed to reach selected router-local services.";
          };

          wan = {
            uplinkV4Cidr = mkOption {
              type = types.str;
              description = "Static IPv4 CIDR assigned on the router's upstream WAN VLAN.";
            };
          };

          manager = mkRouterSegmentOption {
            description = "Private addressing values for the router manager segment.";
          };

          work = mkRouterSegmentOption {
            description = "Private addressing values for the router work segment.";
          };

          main = mkRouterSegmentOption {
            description = "Private addressing values for the router main segment.";
          };

          guest = mkRouterSegmentOption {
            description = "Private addressing values for the router guest segment.";
          };

          iot = mkRouterSegmentOption {
            description = "Private addressing values for the router IoT segment.";
          };
        };

        routerDevices = {
          managerReservationMac = mkOption {
            type = types.str;
            description = "Private MAC address used for the manager-segment DHCP reservation.";
          };

          workReservationMac = mkOption {
            type = types.str;
            description = "Private MAC address used for the work-segment DHCP reservation.";
          };

          daeDirectMacs = mkOption {
            type = types.listOf types.str;
            description = "Private MAC allowlist rendered into the router dae direct rule.";
          };
        };

        tailscale = {
          controlPlaneHost = mkOption {
            type = types.str;
            default = "node.${config.local.infra.primaryDomain}";
            description = "Public hostname for the tailnet control plane.";
          };

          controlPlaneUrl = mkOption {
            type = types.str;
            default = "https://${config.local.infra.tailscale.controlPlaneHost}";
            description = "Public URL for the tailnet control plane.";
          };

          controlPlaneTailnetIPv4 = mkOption {
            type = types.str;
            description = "Tailnet IPv4 address of the public control-plane node.";
          };
        };

        privateConnectivity = {
          sshTargets = mkOption {
            type = types.attrsOf (
              types.submodule {
                options = {
                  secretName = mkOption {
                    type = types.str;
                    description = "Encrypted age secret basename under private/secrets/main/private-connectivity.";
                  };

                  user = mkOption {
                    type = types.str;
                    default = config.local.identity.username;
                    description = "SSH username used for this operator target.";
                  };

                  port = mkOption {
                    type = types.port;
                    default = 22;
                    description = "SSH port used for this operator target.";
                  };
                };
              }
            );
            default = { };
            description = ''
              Private operator SSH targets rendered into main's SSH include file.
              Keys are SSH aliases; values describe which encrypted host endpoint
              secret they should resolve to.
            '';
          };
        };
      };
    };
}
