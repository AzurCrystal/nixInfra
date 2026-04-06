{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    let
      net = config.local.infra.routerAddrs.iot;
    in
    {
      services.kea.dhcp4 = {
        settings = {
          interfaces-config = {
            interfaces = [
              "iot/${net.gatewayV4}"
            ];
          };
          subnet4 = [
            {
              # IOT Interface
              # 2.4G Wlan && Television
              id = 5;
              subnet = net.subnetV4;
              interface = "iot";
              pools = [
                {
                  pool = net.poolV4;
                }
              ];
              option-data = [
                {
                  name = "routers";
                  code = 3;
                  data = net.gatewayV4;
                }
                {
                  name = "domain-name-servers";
                  code = 6;
                  data = net.gatewayV4;
                }
                {
                  name = "ntp-servers";
                  code = 42;
                  data = net.gatewayV4;
                }
              ];
              #reservations-global = false;
              #reservations-in-subnet = true;
              #reservations-out-of-pool = true;
            }
          ];
        };
      };
    };
}
