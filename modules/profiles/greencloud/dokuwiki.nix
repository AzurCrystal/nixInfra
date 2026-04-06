{ ... }:
{
  flake.modules.nixos.greencloud =
    { config, ... }:
    {
      virtualisation.oci-containers.containers = {
        "dokuwiki" = {
          image = "lscr.io/linuxserver/dokuwiki:latest";
          environment = {
            TZ = "Asia/Shanghai";
            PUID = "1000";
            PGID = "100";
          };
          volumes = [
            "dokuwiki:/config"
          ];
          ports = [
            "8000:80"
          ];
          extraOptions = [ ];
        };
      };

      local.reverseProxy.virtualHosts.dokuwiki = {
        domain = config.local.infra.publicServices.wikiHost;
        http2 = true;
        locations."/" = {
          proxyPass = "http://localhost:8000";
          recommendedProxySettings = true;
        };
      };
    };
}
