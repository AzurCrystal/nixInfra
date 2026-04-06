{ ... }:

{
  flake.modules.nixos.aliyun =
    { config, lib, ... }:
    {
      vaultix.settings.hostPubkey = config.local.infra.hostPubkeys.aliyun;

      networking.hostId = "436b289c";

      nix.settings = {
        substituters = lib.mkForce [ "https://mirrors.ustc.edu.cn/nix-channels/store" ];
        extra-substituters = lib.mkForce [ ];
        extra-trusted-public-keys = lib.mkForce [ ];
      };

      vaultix.secrets = {
        acme = {
          file = ../../../private/secrets/aliyun/acme.age;
        };
      };

      security.acme = {
        defaults = {
          dnsProvider = "alidns";
          environmentFile = config.vaultix.secrets.acme.path;
          dnsPropagationCheck = false;
        };
      };

      local.reverseProxy.publicEdge = {
        enable = true;
        udpPorts = [ 443 ];
      };

      networking = {
        firewall = {
          enable = true;
        };
      };
    };
}
