{ inputs, config, ... }:
let
  flakeCacheProfiles = config.flake.lib.nixCacheProfiles;
in
{
  flake.modules.nixos.nix =
    { lib, config, ... }:
    let
      userName = config.local.identity.username;
      unknownCacheProfiles = builtins.filter (
        name: !(builtins.hasAttr name flakeCacheProfiles)
      ) config.local.nix.cacheProfiles;

      selectedCacheProfiles = map (name: flakeCacheProfiles.${name}) (
        builtins.filter (name: builtins.hasAttr name flakeCacheProfiles) config.local.nix.cacheProfiles
      );

      extraSubstituters = lib.unique (
        lib.concatMap (profile: profile.extraSubstituters) selectedCacheProfiles
      );

      extraTrustedPublicKeys = lib.unique (
        lib.concatMap (profile: profile.extraTrustedPublicKeys) selectedCacheProfiles
      );
    in
    {
      options.local.nix.cacheProfiles = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = ''
          Repository-local cache profile names to append to this machine's Nix
          binary cache configuration.
        '';
      };

      config = {
        assertions = [
          {
            assertion = unknownCacheProfiles == [ ];
            message = "Unknown local.nix.cacheProfiles: ${lib.concatStringsSep ", " unknownCacheProfiles}";
          }
        ];

        local.nix.cacheProfiles = lib.mkBefore [
          "common"
          "infra"
        ];

        nix = {
          nixPath = [
            "nixpkgs=${inputs.nixpkgs}"
          ];
          gc.automatic = true;
          optimise.automatic = true;
          settings = {
            experimental-features = [
              "nix-command"
              "flakes"
            ];
            extra-substituters = lib.mkDefault extraSubstituters;
            extra-trusted-public-keys = lib.mkDefault extraTrustedPublicKeys;
          };
        };
        nixpkgs.config.allowUnfree = true;

        preservation.preserveAt."/nix/persistence".users.${userName}.directories = [
          ".cache/nix"
          ".local/share/nix"
        ];
      };
    };
}
