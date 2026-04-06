{ ... }:
{
  flake.modules.nixos.router =
    { config, lib, pkgs, ... }:
    let
      daeTemplatePath = "/run/vaultix/router.dae";
      daeDirectMacs = lib.concatStringsSep "," (
        map (mac: "'${lib.toLower mac}'") config.local.infra.routerDevices.daeDirectMacs
      );
      secretFile = name: "${toString ./.}/../../../../../private/secrets/router/${name}.age";
      secretPath = name: builtins.path {
        path = secretFile name;
        name = "${name}.age";
      };
      daeTemplateSource = builtins.readFile ./router.dae;
      daeTemplateContent = lib.replaceStrings
        [
          "@DAE_SUBSCRIPTION@"
          "@DAE_DIRECT_IP_SET@"
          "@DAE_DIRECT_MACS@"
        ]
        [
          config.vaultix.placeholder."dae-subscription"
          config.vaultix.placeholder."dae-direct-ip-set"
          daeDirectMacs
        ]
        daeTemplateSource;
    in
    {

      systemd.network.enable = true;
      networking.useNetworkd = false;
      networking.useDHCP = false;

      networking.hostId = "5fdbe2e8";
      networking.nameservers = [ "127.0.0.1" ];
      networking.useHostResolvConf = false;

      services.resolved.enable = false;

      vaultix = {
        settings = {
          hostPubkey = config.local.infra.hostPubkeys.router;
        };
      };

      preservation.preserveAt = {
        "/nix/persistence" = {
          directories = [
            "/var/log"
            "/var/lib/nixos"
            "/var/lib/tailscale"
            "/opt/minecraft"
          ];
        };
      };

      environment.systemPackages =  with pkgs;[
        graalvmPackages.graalvm-oracle
        unzip
      ];

      services.dae = {
        configFile = daeTemplatePath;
      };

      systemd.services.dae = {
        after = [ "vaultix-activate.service" ];
        requires = [ "vaultix-activate.service" ];
        restartTriggers = [
          (secretPath "dae-subscription")
          (secretPath "dae-direct-ip-set")
        ];
      };

      security.acme = {
        defaults = {
          dnsProvider = "alidns";
          environmentFile = config.vaultix.secrets.acme.path;
          dnsPropagationCheck = false;
        };
      };

      vaultix.secrets = {
        acme = {
          file = secretPath "acme";
        };
        dae-subscription.file = secretPath "dae-subscription";
        dae-direct-ip-set.file = secretPath "dae-direct-ip-set";
      };

      vaultix.templates.router-dae = {
        name = builtins.baseNameOf daeTemplatePath;
        owner = "root";
        group = "root";
        mode = "0400";
        content = daeTemplateContent;
      };
    };
}
