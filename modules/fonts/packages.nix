{ inputs, lib, ... }:
{
  flake-file.inputs = {
    chinese-fonts-overlay = {
      url = "github:brsvh/chinese-fonts-overlay/365642f6aa0cbbbfd016f6d9e6d9fd1714618d8b";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.modules.nixos.fonts =
    {
      pkgs,
      config,
      ...
    }:
    let
      cfg = config.local.windowsFonts;
      windowsFontsPkg =
        if cfg.outPath != null then cfg.outPath else pkgs.windows-fonts;
    in
    {
      options.local.windowsFonts = with lib; {
        outPath = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = ''
            Optional local store path for a prebuilt windows-fonts package.
            When set, this path is used instead of evaluating pkgs.windows-fonts,
            which avoids rebuilding or re-downloading the upstream ISO on this machine.
            Prefer setting this only in machine-local overrides instead of shared host profiles.
          '';
        };
      };

      config = {
        nixpkgs.overlays = [
          inputs.chinese-fonts-overlay.overlays.default
        ];

        fonts.packages = with pkgs; [
          corefonts
          vista-fonts
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
          noto-fonts-color-emoji
          nerd-fonts.hack
          nerd-fonts.symbols-only
          twemoji-color-font
          wqy_zenhei
          wqy_microhei
          lxgw-wenkai
          windowsFontsPkg
        ];
      };
    };

}
