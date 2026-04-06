{
  flake.modules.nixos.users =
    { lib, config, ... }:
    let
      cfg = config.local.identity;
    in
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

      config = {
        local.identity.homeDirectory = lib.mkDefault "/home/${cfg.username}";

        security.sudo.wheelNeedsPassword = false;
        # Managed with userborn
        users.mutableUsers = true;
      };
    };
}
