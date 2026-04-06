{ inputs, ... }:

{
  flake.modules = {
    nixos.desktop =
      {
        pkgs,
        lib,
        ...
      }:
      {
        imports = with inputs.self.modules.nixos; [
          homeManager
          u2f

          chaotic

          plasma
          # plymouth

          audio
          applications
          editors
          browsers
          im
          onedrive
          spotifyd
          fonts

          xdg
          pgp
          docker
          zsh
          direnv
          mdns

          claude
          codex
          gh
        ];

        # TODO: revert to zen after zfs 2.4 is released
        # boot.kernelPackages = pkgs.linuxPackages_zen;
        # boot.kernelPackages = pkgs.linuxPackages;
        # boot.zfs.package = pkgs.zfs;
        i18n.defaultLocale = lib.mkForce "zh_CN.UTF-8";
        services.libinput.enable = true;
        services.orca.enable = false;
        services.speechd.enable = false;

        environment.systemPackages = with pkgs; [
          nodejs
          pnpm
          uv
        ];

      };
    homeManager.desktop =
      { ... }:
      {
        imports = with inputs.self.modules.homeManager; [
          base
          xdg

          plasma
          editors
          im
          applications
          browsers
          onedrive
          spotifyd
          direnv

          zsh
        ];
      };
  };
}
