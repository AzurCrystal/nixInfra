{ lib, ... }:
{
  flake.modules.nixos.reverseProxy =
    { config, ... }:
    let
      cfg = config.local.reverseProxy;
      inheritedDnsProvider = config.security.acme.defaults.dnsProvider;
      enabledVirtualHosts = lib.filterAttrs (_: host: host.enable) cfg.virtualHosts;
      virtualHostsList = builtins.attrValues enabledVirtualHosts;
      domainNames = map (host: host.domain) virtualHostsList;
      shouldUseManagedAcme =
        host: host.acmeHost != null || host.dnsProvider != null || inheritedDnsProvider != null;
      explicitAcmeHosts = builtins.filter shouldUseManagedAcme virtualHostsList;
      acmeNames = map (
        host: if host.acmeHost != null then host.acmeHost else host.domain
      ) explicitAcmeHosts;

      mkLocation =
        location:
        {
          inherit (location)
            proxyPass
            proxyWebsockets
            recommendedProxySettings
            ;
        }
        // lib.optionalAttrs (location.extraConfig != "") {
          inherit (location) extraConfig;
        };

      mkVirtualHost =
        host:
        {
          serverAliases = host.serverAliases;
          kTLS = host.kTLS;
          forceSSL = host.forceSSL;
          locations = lib.mapAttrs (_: location: mkLocation location) host.locations;
        }
        // (
          if shouldUseManagedAcme host then
            {
              useACMEHost = if host.acmeHost != null then host.acmeHost else host.domain;
            }
          else
            {
              enableACME = true;
            }
        )
        // lib.optionalAttrs host.http2 {
          http2 = true;
        }
        // lib.optionalAttrs (host.extraConfig != "") {
          extraConfig = host.extraConfig;
        };
    in
    {
      config = lib.mkMerge [
        (lib.mkIf (enabledVirtualHosts != { }) {
          assertions = [
            {
              assertion = lib.length domainNames == lib.length (lib.unique domainNames);
              message = "local.reverseProxy.virtualHosts contains duplicate domains.";
            }
            {
              assertion = lib.length acmeNames == lib.length (lib.unique acmeNames);
              message = "local.reverseProxy.virtualHosts contains duplicate ACME certificate names.";
            }
            {
              assertion = builtins.all (host: host.locations != { }) virtualHostsList;
              message = "Each local.reverseProxy virtual host must define at least one location.";
            }
          ];

          services.nginx.enable = true;

          services.nginx.virtualHosts = lib.mapAttrs' (
            _: host: lib.nameValuePair host.domain (mkVirtualHost host)
          ) enabledVirtualHosts;

          security.acme.certs = lib.mkMerge (
            map (host: {
              ${if host.acmeHost != null then host.acmeHost else host.domain} =
                lib.optionalAttrs (host.dnsProvider != null) {
                  dnsProvider = host.dnsProvider;
                }
                // {
                  group = "nginx";
                };
            }) explicitAcmeHosts
          );
        })
        (lib.mkIf cfg.publicEdge.enable {
          assertions = [
            {
              assertion = enabledVirtualHosts != { };
              message = "local.reverseProxy.publicEdge.enable=true requires at least one enabled reverse proxy virtual host.";
            }
          ];

          networking.firewall.allowedTCPPorts = cfg.publicEdge.tcpPorts;
          networking.firewall.allowedUDPPorts = cfg.publicEdge.udpPorts;
        })
      ];
    };
}
