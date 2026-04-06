{
  flake.modules.nixos.headscale =
    { lib, ... }:
    {
      options.local.headscale = with lib; {
        publicDomain = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional public domain used to expose Headscale through the local reverse proxy.";
        };

        dnsProvider = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional ACME DNS provider used when exposing Headscale publicly.";
        };

        derpSecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional secret file used for the embedded DERP configuration.";
        };

        derpPublicIPv4 = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional public IPv4 advertised for the embedded DERP endpoint.";
        };

        derpPublicIPv6 = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional public IPv6 advertised for the embedded DERP endpoint.";
        };
      };
    };
}
