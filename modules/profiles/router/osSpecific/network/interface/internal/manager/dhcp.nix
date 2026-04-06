{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    let
      net = config.local.infra.routerAddrs.manager;
      devices = config.local.infra.routerDevices;
    in
    {
      services.kea.dhcp4 = {
        settings = {
          interfaces-config = {
            interfaces = [
              "manager/${net.gatewayV4}"
            ];
          };
          subnet4 = [
            {
              # Manager Interface
              id = 1;
              subnet = net.subnetV4;
              interface = "manager";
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
              reservations-global = false;
              reservations-in-subnet = true;
              reservations-out-of-pool = true;
              reservations = [
                {
                  hw-address = devices.managerReservationMac;
                  ip-address = net.reservationV4;
                }
              ];
            }
          ];
        };
      };
    };
}
