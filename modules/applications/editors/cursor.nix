{ ... }:
{
  flake.modules.nixos.cursor =
    { pkgs, lib, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = [
        pkgs.code-cursor
      ];

      environment.variables.VISUAL = lib.mkForce "cursor --wait";

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".config/Cursor"
              ".cursor"
            ];
          };
        };
      };
    };
}
