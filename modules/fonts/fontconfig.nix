{
  flake.modules.nixos.fonts =
    { ... }:
    {
      fonts.fontconfig = {
        enable = true;
        defaultFonts = {
          serif = [
            "Noto Serif CJK SC"
            "Noto Serif"
            "Noto Serif CJK TC"
            "Noto Serif CJK JP"
            "Noto Serif CJK KR"
            "Noto Serif CJK HK"
            "Noto Color Emoji"
          ];
          sansSerif = [
            "Noto Sans CJK SC"
            "Noto Sans"
            "Noto Sans CJK TC"
            "Noto Sans CJK JP"
            "Noto Sans CJK KR"
            "Noto Sans CJK HK"
            "Noto Color Emoji"
          ];
          monospace = [
            "Hack Nerd Font Mono"
            "LXGW Wenkai Mono"
            "Consolas"
            "Noto Color Emoji"
          ];
          emoji = [ "Noto Color Emoji" ];
        };
      };
    };
}
