{
  flake.modules.nixos.gh =
    { config, pkgs, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = [
        pkgs.gh
      ];

      preservation.preserveAt."/nix/persistence".users.${userName}.files = [
        ".config/gh/hosts.yml"
      ];
    };
}
