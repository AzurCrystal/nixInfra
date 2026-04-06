{
  flake.modules.nixos.gh =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = [
        pkgs.gh
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".config/gh"
            ];
          };
        };
      };
    };
}
