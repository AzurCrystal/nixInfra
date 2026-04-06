{ ... }:
{
  flake.modules.nixos.router =
    {
      config,
      ...
    }:
    let
      net = config.local.infra.routerAddrs.guest;
    in
    {
      systemd.network = {
        netdevs."20-guest" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "guest";
          };
          vlanConfig.Id = 80;
        };

        networks."50-guest" = {
          matchConfig.Name = "guest";
          address = [
            "fe80::1/64"
            net.gatewayV4Cidr
          ];
          networkConfig = {
            DHCPPrefixDelegation = true;
            IPv6SendRA = true;
            IPv6AcceptRA = false;
          };
          ipv6SendRAConfig = {
            RouterLifetimeSec = 1800;
            Managed = true;
            OtherInformation = true;
          };
          linkConfig.RequiredForOnline = "routable";
        };
      };
    };
}
