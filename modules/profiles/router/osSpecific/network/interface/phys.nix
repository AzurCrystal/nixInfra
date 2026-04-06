{ ... }:
{
  flake.modules.nixos.router = {

    systemd.network.wait-online.anyInterface = true;

    systemd.network.networks = {
      "30-eth0" = {
        matchConfig.MACAddress = "0090.27e0.0505";
      };
      "30-eth1" = {
        matchConfig.MACAddress = "0090.27e0.0506";
      };
    };
  };
}
