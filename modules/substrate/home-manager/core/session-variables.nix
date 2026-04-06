{
  flake.modules.homeManager.sessionVariables =
    { ... }:
    rec {
      systemd.user.sessionVariables = {
        LANG = "zh_CN.UTF-8";
        NIXOS_OZONE_WL = "1";
      };

      home.sessionVariables = systemd.user.sessionVariables;
    };
}
