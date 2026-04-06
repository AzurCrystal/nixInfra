{ ... }:
{
  flake.modules.nixos.greencloud =
    { config, ... }:
    {
      vaultix = {
        settings = {
          hostPubkey = config.local.infra.hostPubkeys.greencloud;
        };
      };

      networking.hostId = "c641b102";
      time.timeZone = "Asia/Tokyo";

      system.stateVersion = "24.11";

      networking = {
        useDHCP = false;
        hostName = "kvm-greencloud-jp";
        nameservers = [
          "8.8.8.8"
          "8.8.4.4"
        ];
        defaultGateway = {
          address = config.local.infra.publicNodes.greencloud.gatewayIpv4;
          interface = "ens3";
        };
        interfaces = {
          "ens3" = {
            useDHCP = false;
            ipv4 = {
              addresses = [
                {
                  address = config.local.infra.publicNodes.greencloud.ipv4;
                  prefixLength = 24;
                }
              ];
            };
          };
        };
      };
      services.chrony = {
        enable = true;
      };

      local.reverseProxy.publicEdge = {
        enable = true;
        udpPorts = [ 443 ];
      };

      networking = {
        nftables = {
          enable = true;
        };
        firewall = {
          enable = true;
          allowedTCPPorts = [ 22 ];
        };
      };

      security.acme = {
        defaults = {
          email = "acme@${config.local.infra.domains.wikiZone}";
        };
      };

    };

}
