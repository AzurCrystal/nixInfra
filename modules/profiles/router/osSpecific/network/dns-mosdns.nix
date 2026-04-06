{ inputs, ... }:
let
  mosdnsTemplatePath = "/run/vaultix/router-mosdns.json";
  secretFile = name: "${toString ./.}/../../../../../private/secrets/router/${name}.age";
  secretPath = name: builtins.path {
    path = secretFile name;
    name = "${name}.age";
  };
in
{
  flake-file.inputs = {
    oisd = {
      url = "github:sjhgvr/oisd";
      flake = false;
    };
  };

  flake.modules.nixos.router =
    { pkgs, config, ... }:
    let
      domain = config.local.infra.primaryDomain;
      routerAddrs = config.local.infra.routerAddrs;
      aliyunIPv4 = config.local.infra.publicNodes.aliyun.ipv4;
      controlPlaneHost = config.local.infra.tailscale.controlPlaneHost;
      controlPlaneTailnetIPv4 = config.local.infra.tailscale.controlPlaneTailnetIPv4;
      headplaneHost = config.local.infra.publicServices.headplaneHost;
      planarallyHost = config.local.infra.publicServices.planarallyHost;
      mosdnsConfig = {
        log.level = "info";
        api.http = ":9154";

        plugins = [
          # Hosts
          {
            tag = "hosts-ts";
            type = "hosts";
            args.entries = [
              "${controlPlaneHost} ${controlPlaneTailnetIPv4}"
              "domain:${domain} ${controlPlaneTailnetIPv4}"
            ];
          }
          {
            tag = "hosts-v4";
            type = "hosts";
            args.entries = [
              "${controlPlaneHost} ${aliyunIPv4}"
              "${planarallyHost} ${aliyunIPv4}"
              "${headplaneHost} ${aliyunIPv4}"
              "domain:${domain} ${routerAddrs.manager.gatewayV4}"
            ];
          }
          {
            tag = "hosts-v4-main";
            type = "hosts";
            args.entries = [
              "${controlPlaneHost} ${aliyunIPv4}"
              "${planarallyHost} ${aliyunIPv4}"
              "${headplaneHost} ${aliyunIPv4}"
              "domain:${domain} ${routerAddrs.main.gatewayV4}"
            ];
          }
          {
            tag = "hosts-v4-work";
            type = "hosts";
            args.entries = [
              "${controlPlaneHost} ${aliyunIPv4}"
              "${planarallyHost} ${aliyunIPv4}"
              "${headplaneHost} ${aliyunIPv4}"
              "domain:${domain} ${routerAddrs.work.gatewayV4}"
            ];
          }
          {
            tag = "geosite-cn";
            type = "domain_set";
            args.files = with inputs.self.packages.${pkgs.stdenv.hostPlatform.system}; [
              "${mosdns-geosite}/geosite_cn.txt"
              "${mosdns-geosite}/geosite_apple-cn.txt"
              "${mosdns-geosite}/geosite_google-cn.txt"
              "${mosdns-geosite}/geosite_tld-cn.txt"
            ];
          }
          {
            tag = "geosite-not-cn";
            type = "domain_set";
            args.files = [
              "${inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mosdns-geosite}/geosite_geolocation-!cn.txt"
            ];
          }
          {
            tag = "cache-cn";
            type = "cache";
            args = {
              size = 131072;
              lazy_cache_ttl = 259200;
              dump_file = "/tmp/cache.dump";
            };
          }
          {
            tag = "upstream-aboard";
            type = "forward";
            args.concurrent = 2;
            args.upstreams = [
              {
                addr = "tls://${config.vaultix.placeholder."mosdns-nextdns-profile"}.dns.nextdns.io";
                dial_addr = "45.90.28.0";
                enable_pipeline = true;
              }
              {
                addr = "tls://1.1.1.1";
                enable_pipeline = true;
              }
            ];
          }
          {
            tag = "upstream-domestic";
            type = "forward";
            args.concurrent = 2;
            args.upstreams = [
              {
                tag = "alidns";
                addr = "quic://dns.alidns.com:853";
                dial_addr = "223.5.5.5";
              }
              {
                tag = "dnspod";
                addr = "tls://dot.pub";
                dial_addr = "1.12.12.21";
                enable_pipeline = true;
              }
            ];
          }
          {
            tag = "forward-aboard";
            type = "sequence";
            args = [
              { exec = "cache 65536"; }
              { exec = "$upstream-aboard"; }
            ];
          }
          {
            tag = "forward-domestic";
            type = "sequence";
            args = [
              { exec = "$cache-cn"; }
              { exec = "ecs 112.254.203.241"; }
              { exec = "$upstream-domestic"; }
            ];
          }
          {
            tag = "fallback-domestic";
            type = "sequence";
            args = [
              { exec = "cache 4096"; }
              { exec = "$forward-domestic"; }
            ];
          }
          {
            tag = "fallback";
            type = "fallback";
            args = {
              primary = "forward-aboard";
              secondary = "fallback-domestic";
              threshold = 5000;
            };
          }
          {
            tag = "main";
            type = "sequence";
            args = [
              {
                matches = [ "client_ip 100.64.0.0/10" ];
                exec = "$hosts-ts";
              }
              {
                matches = [ "client_ip ${routerAddrs.work.subnetV4}" ];
                exec = "$hosts-v4-work";
              }
              {
                matches = [ "client_ip ${routerAddrs.main.subnetV4}" ];
                exec = "$hosts-v4-main";
              }
              {
                exec = "$hosts-v4";
              }
              {
                matches = [ "qname $geosite-cn" ];
                exec = "$forward-domestic";
              }
              {
                matches = [ "has_resp" ];
                exec = "accept";
              }
              { exec = "$fallback"; }
            ];
          }
          {
            type = "udp_server";
            args = {
              entry = "main";
              listen = ":53";
            };
          }
          {
            type = "tcp_server";
            args = {
              entry = "main";
              listen = ":53";
            };
          }
        ];
      };
    in
    {
      imports = with inputs.self.modules.nixos; [
        mosdns
      ];

      local.services.mosdns.configFile = mosdnsTemplatePath;

      vaultix.secrets.mosdns-nextdns-profile.file = secretPath "mosdns-nextdns-profile";

      vaultix.templates.router-mosdns = {
        name = builtins.baseNameOf mosdnsTemplatePath;
        owner = "root";
        group = "root";
        mode = "0400";
        content = builtins.toJSON mosdnsConfig;
      };

      systemd.services.mosdns = {
        after = [ "vaultix-activate.service" ];
        requires = [ "vaultix-activate.service" ];
        restartTriggers = [ (secretPath "mosdns-nextdns-profile") ];
      };
    };
}
