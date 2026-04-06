{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    let
      net = config.local.infra.routerAddrs.guest;
    in
    {
      services.kea.dhcp4 = {
        settings = {
          interfaces-config = {
            interfaces = [
              "guest/${net.gatewayV4}"
            ];
          };
          subnet4 = [
            {
              # Use Global DNS For these devices
              # Never admit any direct access to any device
              id = 4;
              subnet = net.subnetV4;
              interface = "guest";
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
                  data = "119.29.29.29"; # Public DNS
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
