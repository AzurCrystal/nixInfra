{
  flake.modules.nixos.lightrag =
    { config, lib, ... }:
    let
      cfg = config.local.services.lightrag;
      proxyHost =
        if cfg.listenAddress == "0.0.0.0" || cfg.listenAddress == "::" then
          "127.0.0.1"
        else if lib.hasInfix ":" cfg.listenAddress then
          "[${cfg.listenAddress}]"
        else
          cfg.listenAddress;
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
