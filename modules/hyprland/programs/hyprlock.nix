{ ... }:

{
  flake.modules.homeManager.hyprland =
    { ... }:
    {
      programs.hyprlock = {
        enable = true;
        settings = {
          general = {
            hide_cursor = true;
            ignore_empty_input = true;
          };

          background = [
            {
              path = "screenshot";
              blur_passes = 3;
              blur_size = 8;
            }
          ];

          "input-field" = [
            {
              size = "260, 52";
              position = "0, -80";
              monitor = "";
              dots_center = true;
              fade_on_empty = false;
              font_color = "rgb(cdd6f4)";
              inner_color = "rgb(1e1e2e)";
              outer_color = "rgb(89b4fa)";
              outline_thickness = 2;
              placeholder_text = "Password...";
            }
          ];
        };
      };
    };
}
