{ ... }:
{
  flake.modules.nixos.router =
    { config, lib, ... }:
    let
      routerAddrs = config.local.infra.routerAddrs;
      allowedCidrs = [
        routerAddrs.work.subnetV4
        routerAddrs.manager.subnetV4
        routerAddrs.main.subnetV4
        routerAddrs.tailnetClientV4
        "127.0.0.1"
        "localhost"
      ];
    in
    {
      services.samba-wsdd = {
        enable = true;
        openFirewall = true;
      };
      # TODO migrate to samba + avahi
      services.avahi = {
        publish = {
          enable = true;
          userServices = true;
        };
        nssmdns4 = true;
        enable = true;
        openFirewall = true;
      };

      services.samba = {
        enable = true;
        openFirewall = true;
        settings = {
          global = {
            "workgroup" = "WORKGROUP";
            "server string" = "router";
            "netbios name" = "router";
            "security" = "user";
            "use sendfile" = "yes";
            #"max protocol" = "smb2";
            # note: localhost is the ipv6 localhost ::1
            "hosts allow" = lib.concatStringsSep " " allowedCidrs;
            "hosts deny" = "0.0.0.0/0";
            "guest account" = "nobody";
            "map to guest" = "bad user";
          };
          "work" = {
            "path" = "/opt/work";
            "browseable" = "yes";
            "read only" = "no";
            "guest ok" = "yes";
            "create mask" = "0644";
            "directory mask" = "0755";
          };
        };
      };
    };
}
