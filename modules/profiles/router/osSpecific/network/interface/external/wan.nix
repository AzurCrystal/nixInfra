{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    {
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
