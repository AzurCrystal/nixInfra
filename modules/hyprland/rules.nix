{ ... }:

{
  flake.modules.homeManager.hyprland =
    { ... }:
    let
      imClassRegex = "^(QQ|TelegramDesktop|org\\.telegram\\.desktop|telegram-desktop)$";
      qqViewerTitleRegex = "^(.+查看器|.+播放器)$";
    in
    {
      wayland.windowManager.hyprland.settings = {
        windowrule = [
          "match:class .*, suppress_event maximize"
          "match:class ^QQ$, match:title ${qqViewerTitleRegex}, float on, center on"
          "match:class ${imClassRegex}, match:modal true, float on, center on"
          "match:class ${imClassRegex}, match:content 1, float on, center on"
          "match:class ${imClassRegex}, match:content 2, float on, center on"
        ];

        layerrule = [
          "no_anim on, match:namespace ^(rofi)$"
        ];
      };
    };
}
