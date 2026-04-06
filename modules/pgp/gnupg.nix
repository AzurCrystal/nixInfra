{
  flake.modules.nixos.pgp =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      programs.gnupg.agent = {
        enable = true;
        enableSSHSupport = true;
      };

      preservation.preserveAt."/nix/persistence".users.${userName}.directories = [
        ".gnupg"
      ];
    };
}
