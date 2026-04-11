{ inputs, ... }:

{
  flake-file.inputs = {
    vaultix = {
      url = "github:milieuim/vaultix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        rust-overlay.follows = "rust-overlay";
      };
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  imports = [
    inputs.vaultix.flakeModules.default
  ];

  flake.vaultix = {
    #FIXME  add flake meta
    # WSL hosts intentionally stay off the normal vaultix-enabled substrate path.
    nodes = builtins.removeAttrs inputs.self.nixosConfigurations [ "wsl-main" ];
    identity = ../../../../private/secrets/age-yubikey-identity-72a7b2a1.txt;
    cache = "./private/secrets/cache";
  };

  flake.modules.nixos.vaultix =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    {
      imports = [
        inputs.vaultix.nixosModules.default
      ];

      environment.systemPackages = with pkgs; [
        age-plugin-yubikey
      ];

      systemd.services = {
        "vaultix-activate" = {
          restartIfChanged = true;
          restartTriggers = [ config.vaultix.settings.cacheInStore ];
        };

        "vaultix-activate-before-user" = {
          restartIfChanged = true;
          restartTriggers = [ config.vaultix.settings.cacheInStore ];
        };
      };

    };
}
