{
  flake.modules.homeManager.vterm =
    { ... }:
    {
      programs.alacritty = {
        enable = true;
        theme = "one_dark";
        settings = {
          font = {
            size = 12;
            normal = {
              family = "Mono";
              style = "Regular";
            };
            bold = {
              family = "Mono";
              style = "Bold";
            };
            italic = {
              family = "Mono";
              style = "Italic";
            };
            bold_italic = {
              family = "Mono";
              style = "Bold Italic";
            };
          };
        };
      };
    };
}
