{
  flake.modules.nixos.newApi =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.newApi;
      proxyHost = "127.0.0.1";
    in
    {
      config = lib.mkIf cfg.enable {
        local.reverseProxy.virtualHosts = lib.mkIf cfg.nginx.enable {
          ${cfg.nginx.domain} = {
            domain = cfg.nginx.domain;
            serverAliases = cfg.nginx.serverAliases;
            dnsProvider = cfg.nginx.dnsProvider;
            locations."/" = {
              proxyPass = "http://${proxyHost}:${toString cfg.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;
            };
          };
        };

        networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];
      };
    };
}
