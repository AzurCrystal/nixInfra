{ ... }:
{
  flake.modules.nixos.vscode =
    { pkgs, lib, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = [
        pkgs.vscode
      ];

      environment.variables.VISUAL = lib.mkForce "code --wait";

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".config/Code"
              ".vscode"
            ];
          };
        };
      };
    };
}
