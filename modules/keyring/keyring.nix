{
  flake.modules.nixos.keyring =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      services.gnome.gnome-keyring.enable = true;
      programs.seahorse.enable = true;

      preservation.preserveAt."/nix/persistence".users.${userName}.directories = [
        ".local/share/keyrings"
      ];
    };
}
