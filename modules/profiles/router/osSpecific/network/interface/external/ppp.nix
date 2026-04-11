{ ... }:
let
  pppoeAuthTemplatePath = "/run/vaultix/pppoe-unicom-auth.conf";
  secretFile = name: "${toString ./.}/../../../../../../../private/secrets/router/${name}.age";
  secretPath = name: builtins.path {
    path = secretFile name;
    name = "${name}.age";
  };
in
{
  flake.modules.nixos.router =
    { config, pkgs, ... }:
    {
      systemd.network.networks."50-ppp0" = {
        matchConfig.Name = "ppp0";
        networkConfig = {
          DHCP = "ipv6";
          KeepConfiguration = "static";
          # With IPv6 forwarding enabled, networkd otherwise suppresses RA on
          # managed uplinks and the DHCPv6-PD client never starts on ppp0.
          IPv6AcceptRA = true;
        };
        dhcpV6Config = {
          UseDNS = false;
          UseHostname = false;
          UseDomains = false;
          UseAddress = false;
          UseDelegatedPrefix = true;
          # The upstream RA is present on ppp0, but networkd still fails to
          # start DHCPv6-PD opportunistically. Solicit proactively instead.
          WithoutRA = "solicit";
        };
        ipv6AcceptRAConfig = {
          DHCPv6Client = "always";
          UseDNS = false;
        };
        routes = [
          {
            Gateway = "0.0.0.0";
          }
          {
            Gateway = "::";
          }
        ];
      };

      services.pppd = {
        enable = true;
        peers.unicom = {
          autostart = true;
          enable = true;
          config = ''
            plugin pppoe.so wan
            file ${pppoeAuthTemplatePath}
            usepeerdns
            defaultroute
            ifname ppp0
          '';
        };
      };

      vaultix.secrets = {
        pppoe-unicom-name.file = secretPath "pppoe-unicom-name";
        pppoe-unicom-password.file = secretPath "pppoe-unicom-password";
      };

      vaultix.templates.pppoe-unicom-auth = {
        name = builtins.baseNameOf pppoeAuthTemplatePath;
        owner = "root";
        group = "root";
        mode = "0400";
        content = ''
          name "${config.vaultix.placeholder."pppoe-unicom-name"}"
          password "${config.vaultix.placeholder."pppoe-unicom-password"}"
        '';
      };

      systemd.services.pppd-unicom = {
        after = [ "vaultix-activate.service" ];
        requires = [ "vaultix-activate.service" ];
        restartTriggers = [
          (secretPath "pppoe-unicom-name")
          (secretPath "pppoe-unicom-password")
        ];
      };

      # MSS
      networking.nftables.tables = {
        mangle = {
          enable = true;
          family = "inet";
          content = ''
            chain forward {
              type filter hook forward priority mangle; policy accept;
              iifname "ppp0" tcp flags syn tcp option maxseg size set rt mtu
              oifname "ppp0" tcp flags syn tcp option maxseg size set rt mtu
            }
          '';
        };
      };

      # networking.nat = {
      #   enable = false;
      #   externalInterface = "ppp0";
      # };

      environment.systemPackages = with pkgs; [
        ppp
        ndisc6
      ];
    };

}
