{ ... }:
{
  flake.modules.nixos.router =
    {
      config,
      ...
    }:
    let
      net = config.local.infra.routerAddrs.iot;
    in
    {

      systemd.network = {
        netdevs."20-iot" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "iot";
          };
          vlanConfig.Id = 90;
        };

        networks."50-iot" = {
          matchConfig.Name = "iot";
          address = [
            net.gatewayV4Cidr
            "fe80::1/64"
          ];
          linkConfig.RequiredForOnline = "routable";
          networkConfig = {
            DHCPPrefixDelegation = true;
            IPv6SendRA = true;
            IPv6AcceptRA = false;
          };
          ipv6SendRAConfig = {
            RouterLifetimeSec = 1800;
            EmitDNS = true;
            DNS = "fe80::1";
            Managed = true;
            OtherInformation = true;
          };
        };
      };
    };
}
