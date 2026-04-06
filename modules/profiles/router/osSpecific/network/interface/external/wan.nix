{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    {
      boot.kernel.sysctl = {
        "net.ipv6.conf.wan.accept_ra" = 2;
        "net.ipv6.conf.wan.autoconf" = 1;
      };

      systemd.network = {
        netdevs."20-wan" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "wan";
          };
          vlanConfig.Id = 100;
        };

        networks."50-wan" = {
          matchConfig.Name = "wan";
          address = [
            config.local.infra.routerAddrs.wan.uplinkV4Cidr
          ];
          linkConfig.RequiredForOnline = "routable";
        };
      };
    };

}
