{ inputs, ... }:

{
  flake.modules.homeManager.hyprland =
    {
      lib,
      pkgs,
      osConfig,
      ...
    }:
    let
      hyprlandContribPackages = inputs.hyprland-contrib.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages =
        with pkgs;
        [
          brightnessctl
          pamixer
          pavucontrol
          playerctl
          hyprlandContribPackages.cycle-layout
          hyprlandContribPackages.grimblast
          hyprlandContribPackages.hdrop
          hyprlandContribPackages.hyprosd-mako
          hyprlandContribPackages.hyprprop
          hyprlandContribPackages.scratchpad
          hyprlandContribPackages.shellevents
          hyprlandContribPackages.try_swap_workspace
        ]
        ++ lib.optionals osConfig.networking.networkmanager.enable [
          networkmanagerapplet
        ]
        ++ lib.optionals osConfig.services.blueman.enable [
          blueman
        ];
    };
}
