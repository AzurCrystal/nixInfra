{ ... }:
{
  flake.modules.nixos.router =
    {
      ...
    }:
    {
      systemd.network = {
        netdevs."10-bond0" = {
          netdevConfig = {
            Kind = "bond";
            Name = "bond0";
          };
          bondConfig = {
            Mode = "802.3ad";
            TransmitHashPolicy = "layer3+4";
          };
        };

        networks = {
          "30-eth0" = {
            networkConfig.Bond = "bond0";
          };
          "30-eth1" = {
            networkConfig.Bond = "bond0";
          };
          "40-bond0" = {
            matchConfig.Name = "bond0";
            vlan = [
              "manager"
              "work"
              "main"
              "guest"
              "iot"
              "wan"
            ];
            networkConfig.LinkLocalAddressing = "no";
            linkConfig = {
              RequiredForOnline = "carrier";
            };
          };
        };
      };
    };

}
