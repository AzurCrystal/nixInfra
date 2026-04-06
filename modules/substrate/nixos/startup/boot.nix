{
  flake.modules.nixos.boot =
    { ... }:
    {
      boot.loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 10;
          consoleMode = "auto";
        };
      };

      system.nixos-init.enable = true;

      boot.initrd = {
        systemd.enable = true;
        network.enable = true;
      };

      services.userborn.enable = true;

      system.etc.overlay = {
        enable = true;
        mutable = true;
      };
    };
}
