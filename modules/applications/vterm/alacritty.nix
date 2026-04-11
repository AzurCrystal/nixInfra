{
  flake.modules.homeManager.vterm =
    { osConfig, ... }:
    let
      fixedWidthFont = osConfig.local.theme.fonts.fixedWidth;
    in
    {
      programs.alacritty = {
        enable = true;
        theme = "dracula";
        settings = {
          font = {
            size = 12;
            normal = {
              family = fixedWidthFont.family;
              style = "Regular";
            };
            bold = {
              family = fixedWidthFont.family;
              style = "Bold";
            };
            italic = {
              family = fixedWidthFont.family;
              style = "Italic";
            };
            bold_italic = {
              family = fixedWidthFont.family;
              style = "Bold Italic";
            };
          };
        };
      };
    };
}
