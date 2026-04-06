{
  flake.modules.nixos.mcpMemoryService =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.mcpMemoryService;
      dashboardProxyHost =
        if cfg.listenAddress == "0.0.0.0" || cfg.listenAddress == "::" then
          "127.0.0.1"
        else if lib.hasInfix ":" cfg.listenAddress then
          "[${cfg.listenAddress}]"
        else
          cfg.listenAddress;
      remoteProxyHost =
        if cfg.remoteListenAddress == "0.0.0.0" || cfg.remoteListenAddress == "::" then
          "127.0.0.1"
        else if lib.hasInfix ":" cfg.remoteListenAddress then
          "[${cfg.remoteListenAddress}]"
        else
          cfg.remoteListenAddress;
    in
    {
      config = lib.mkIf cfg.enable {
        local.reverseProxy.virtualHosts = lib.mkIf cfg.nginx.enable {
          ${cfg.nginx.domain} = {
            domain = cfg.nginx.domain;
            serverAliases = cfg.nginx.serverAliases;
            dnsProvider = cfg.nginx.dnsProvider;
            locations =
              lib.optionalAttrs cfg.streamableHttp {
                "= /mcp" = {
                  proxyPass = "http://${remoteProxyHost}:${toString cfg.remotePort}/mcp";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
                "= /mcp/" = {
                  proxyPass = "http://${remoteProxyHost}:${toString cfg.remotePort}/mcp/";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
                "/.well-known/" = {
                  proxyPass = "http://${remoteProxyHost}:${toString cfg.remotePort}";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
              }
              // lib.optionalAttrs (cfg.streamableHttp && cfg.enableOauth) {
                "/oauth/" = {
                  proxyPass = "http://${remoteProxyHost}:${toString cfg.remotePort}";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
              }
              // lib.optionalAttrs cfg.enableDashboard {
                "/static/" = {
                  proxyPass = "http://${dashboardProxyHost}:${toString cfg.port}";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
                "/api/" = {
                  proxyPass = "http://${dashboardProxyHost}:${toString cfg.port}";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
                "/" = {
                  proxyPass = "http://${dashboardProxyHost}:${toString cfg.port}";
                  proxyWebsockets = true;
                  recommendedProxySettings = true;
                };
              };
          };
        };

        networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall (
          lib.optionals cfg.enableDashboard [ cfg.port ]
          ++ lib.optionals (cfg.streamableHttp || cfg.sse) [ cfg.remotePort ]
        );
      };
    };
}
