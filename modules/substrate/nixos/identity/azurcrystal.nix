{
  flake.modules.nixos.users =
    { config, pkgs, ... }:
    let
      identity = config.local.identity;
      userName = identity.username;
    in
    {
      nix.settings.trusted-users = [ userName ];
      users.users.${userName} = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "docker"
        ];
        uid = identity.uid;
        home = identity.homeDirectory;
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHXFRJaXs5YqmlHdaxGLeLl+BIskX8V3w0/JAj3s2F83"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKE7LQSv6+oqs2hcd4+t+1eYSe4HK5zufaOM7vxHtTmz"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILyRoLZ0CMTK9hZfAwsbzSBjIOsnXlJ0pRZCSPsyzfF1"
        ];
        hashedPasswordFile = config.vaultix.secrets.azurcrystal.path;
        shell = pkgs.bash;
      };

      vaultix = {
        secrets.azurcrystal = {
          file = ../../../../private/secrets/azurcrystal.age;
        };
        beforeUserborn = [
          "azurcrystal"
        ];
      };

      services.displayManager.autoLogin.user = userName;

      preservation.preserveAt = {
        "/nix/persistence".users.${userName}.directories = [
          {
            directory = ".ssh";
            mode = "0700";
          }
        ];
      };
    };
}
