{ lib, ... }:
{
  flake.modules.nixos.reverseProxy =
    { ... }:
    {
      options.local.reverseProxy = with lib; {
        virtualHosts = mkOption {
          type = types.attrsOf (
            types.submodule {
              options = {
                enable = mkEnableOption "reverse proxy virtual host" // {
                  default = true;
                };

                domain = mkOption {
                  type = types.str;
                  description = "Primary domain exposed by this reverse proxy host.";
                };

                serverAliases = mkOption {
                  type = types.listOf types.str;
                  default = [ ];
                  description = "Additional server aliases for the nginx virtual host.";
                };

                acmeHost = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = "Optional certificate name used by `useACMEHost`; defaults to `domain`.";
                };

                dnsProvider = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = "Optional ACME DNS provider for the generated certificate.";
                };

                forceSSL = mkOption {
                  type = types.bool;
                  default = true;
                  description = "Whether the generated virtual host should redirect HTTP traffic to HTTPS.";
                };

                kTLS = mkOption {
                  type = types.bool;
                  default = true;
                  description = "Whether the generated virtual host should enable kTLS.";
                };

                http2 = mkOption {
                  type = types.bool;
                  default = false;
                  description = "Whether to enable HTTP/2 on the generated virtual host.";
                };

                extraConfig = mkOption {
                  type = types.lines;
                  default = "";
                  description = "Extra nginx virtual host configuration appended to the generated virtual host.";
                };

                locations = mkOption {
                  default = { };
                  description = "Nginx locations for this reverse proxy virtual host.";
                  type = types.attrsOf (
                    types.submodule {
                      options = {
                        proxyPass = mkOption {
                          type = types.str;
                          description = "Upstream target used for `proxyPass`.";
                        };

                        proxyWebsockets = mkOption {
                          type = types.bool;
                          default = false;
                          description = "Whether to enable websocket proxying for this location.";
                        };

                        recommendedProxySettings = mkOption {
                          type = types.bool;
                          default = true;
                          description = "Whether to enable nginx recommended proxy settings for this location.";
                        };

                        extraConfig = mkOption {
                          type = types.lines;
                          default = "";
                          description = "Extra nginx location configuration appended to the generated location.";
                        };
                      };
                    }
                  );
                };
              };
            }
          );
          default = { };
        };

        publicEdge = mkOption {
          default = { };
          description = "Optional public edge firewall rules paired with repo-managed reverse proxy hosts.";
          type = types.submodule {
            options = {
              enable = mkEnableOption "public edge firewall rules for reverse proxy hosts";

              tcpPorts = mkOption {
                type = types.listOf types.port;
                default = [
                  80
                  443
                ];
                description = "TCP ports opened on hosts that expose repo-managed reverse proxy virtual hosts publicly.";
              };

              udpPorts = mkOption {
                type = types.listOf types.port;
                default = [ ];
                description = "Optional UDP ports opened for public reverse proxy traffic such as HTTP/3.";
              };
            };
          };
        };
      };
    };
}
