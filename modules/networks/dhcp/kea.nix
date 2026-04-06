{
  flake.modules.nixos.kea =
    { ... }:
    {
      services.kea = {
        dhcp4 = {
          enable = true;
          settings = {
            interfaces-config = {
              dhcp-socket-type = "raw";
              service-sockets-max-retries = 5;
              service-sockets-retry-wait-time = 5000;
            };
            lease-database = {
              type = "memfile";
              persist = true;
              name = "/var/lib/kea/dhcp4.leases";
            };
            rebind-timer = 7200;
            renew-timer = 3600;
            valid-lifetime = 43200;
          };
        };
        # RA will do it job
        dhcp6 = {
          enable = false;
        };
      };
    };

}
