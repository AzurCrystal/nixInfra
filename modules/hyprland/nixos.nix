{ ... }:

{
  flake.modules.nixos.hyprland =
    { ... }:
    {
      programs.hyprland = {
        enable = true;
        withUWSM = true;
      };

      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };

      services = {
        blueman.enable = true;
        gvfs.enable = true;
      };

      security.pam.services.hyprlock = { };
    };
}
