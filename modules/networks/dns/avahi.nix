{
  flake.modules.nixos.mdns =
    { ... }:
    {
      services.resolved.enable = false;

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
        publish = {
          enable = true;
          userServices = true;
        };
      };
    };
}
