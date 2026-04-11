{ ... }:
{
  flake.modules.nixos.kicad =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = with pkgs; [
        kicad
      ];

      preservation.preserveAt."/nix/persistence".users.${userName}.directories = [
        ".config/kicad"
      ];
    };
}
