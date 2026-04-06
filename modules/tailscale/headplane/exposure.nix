{ ... }:
{
  flake.modules.nixos.headplane =
    { config, lib, ... }:
    let
      cfg = config.local.headplane;
    in
    {
      config = lib.mkIf (cfg.publicDomain != null) {
        local.reverseProxy.virtualHosts.headplane = {
          domain = cfg.publicDomain;
          dnsProvider = cfg.dnsProvider;
          locations."/" = {
            proxyPass = "http://localhost:${toString config.services.headplane.settings.server.port}";
            proxyWebsockets = true;
            recommendedProxySettings = true;
          };
        };
      };
    };
}
