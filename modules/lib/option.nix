{ lib, ... }:
{
  options.flake.lib = lib.mkOption {
    type = lib.types.submodule {
      freeformType = lib.types.attrsOf lib.types.unspecified;

      options.nixCacheProfiles = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              extraSubstituters = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
              };

              extraTrustedPublicKeys = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
              };
            };
          }
        );
        default = { };
      };
    };
    default = { };
  };
}
