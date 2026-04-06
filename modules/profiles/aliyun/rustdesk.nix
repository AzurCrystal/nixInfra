{ ... }:
{
  flake.modules.nixos.aliyun =
    { config, ... }:
    {
      services.rustdesk-server = {
        enable = true;
        openFirewall = true;
        signal = {
          enable = true;
          relayHosts = [
            config.local.infra.tailscale.controlPlaneHost
          ];
        };
        relay = {
          enable = true;
        };
      };
    };
}
