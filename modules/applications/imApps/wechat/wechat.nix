{
  flake.modules.nixos.wechat =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt."/nix/persistence" = {
        users.${userName}.directories = [
          ".xwechat"
        ];
      };
    };

  flake.modules.homeManager.wechat =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        wechat
      ];
    };
}
