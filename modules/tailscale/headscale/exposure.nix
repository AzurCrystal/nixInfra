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
      config = lib.mkIf (cfg.publicDomain != null) {
        services.headscale.settings.server_url = "https://${cfg.publicDomain}";

        networking.hosts = {
          "127.0.0.1" = [ cfg.publicDomain ];
          "::1" = [ cfg.publicDomain ];
        };

        services.headscale.settings.derp.server =
          lib.optionalAttrs (cfg.derpPublicIPv4 != null) {
            ipv4 = cfg.derpPublicIPv4;
          }
          // lib.optionalAttrs (cfg.derpPublicIPv6 != null) {
            ipv6 = cfg.derpPublicIPv6;
          };

        local.reverseProxy.virtualHosts.headscale = {
          domain = cfg.publicDomain;
          dnsProvider = cfg.dnsProvider;
          locations."/" = {
            proxyPass = "http://localhost:${toString config.services.headscale.port}";
            proxyWebsockets = true;
            recommendedProxySettings = true;
          };
        };
      };
    };
}
