{ inputs, ... }:
{
  flake-file.inputs.nixos-wsl = {
    url = "github:nix-community/NixOS-WSL";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.wsl =
    { config, lib, ... }:
    {
      options.local.identity = with lib; {
        username = mkOption {
          type = types.str;
          default = "azurcrystal";
          description = "Primary interactive user managed by this personal infrastructure repository.";
        };

        uid = mkOption {
          type = types.int;
          default = 1000;
          description = "UID of the primary interactive user.";
        };

        group = mkOption {
          type = types.str;
          default = "users";
          description = "Primary group used for the repository's interactive user assumptions.";
        };

        homeDirectory = mkOption {
          type = types.str;
          description = "Home directory path for the primary interactive user.";
        };

        displayName = mkOption {
          type = types.str;
          default = "AzurCrystal";
          description = "Display name used for repository-local personal identity defaults.";
        };

        email = mkOption {
          type = types.str;
          default = "${config.local.identity.username}@${config.local.infra.domains.intlZone}";
          description = "Email used for repository-local personal identity defaults.";
        };
      };

      imports = [
        inputs.nixos-wsl.nixosModules.wsl
      ]
      ++ (with inputs.self.modules.nixos; [
        nix
        doc
        base
        infra
        inventory
        preservation
      ]);

      config = {
        preservation.enable = lib.mkForce false;

        wsl = {
          enable = true;
          defaultUser = lib.mkDefault config.local.identity.username;
        };

        local.identity.homeDirectory = lib.mkDefault "/home/${config.local.identity.username}";

        services.userborn.enable = true;
        users.mutableUsers = true;

        programs.bash.loginShellInit = lib.mkDefault "nixos-wsl-welcome";
      };
    };
}
