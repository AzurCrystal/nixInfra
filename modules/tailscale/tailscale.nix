{
  flake.modules.nixos.tailscale =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.tailscale;
    in
    {
      options.local.tailscale = with lib; {
        authKeySecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional Vaultix secret file used as the Tailscale auth key.";
        };

        loginServerUrl = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional Tailscale login server URL. Defaults to the repository-local control plane.";
        };

        useRoutingFeatures = mkOption {
          type = types.nullOr (types.enum [ "client" "server" "both" ]);
          default = null;
          description = "Optional routing mode passed to `services.tailscale.useRoutingFeatures`.";
        };

        acceptRoutes = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to pass `--accept-routes=true` during tailscale up.";
        };

        acceptDns = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to pass `--accept-dns=true` during tailscale up.";
        };

        advertiseRoutes = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Subnet routes advertised by this node during tailscale up.";
        };

        extraUpFlags = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Additional tailscale up flags appended after the repo-local defaults.";
        };
      };

      config =
        let
          loginServerUrl =
            if cfg.loginServerUrl != null then cfg.loginServerUrl else config.local.infra.tailscale.controlPlaneUrl;
          generatedUpFlags =
            [
              "--login-server=${loginServerUrl}"
              "--accept-routes=${if cfg.acceptRoutes then "true" else "false"}"
              "--accept-dns=${if cfg.acceptDns then "true" else "false"}"
            ]
            ++ lib.optional (cfg.advertiseRoutes != [ ]) "--advertise-routes=${lib.concatStringsSep "," cfg.advertiseRoutes}"
            ++ cfg.extraUpFlags;
        in
        lib.mkMerge [
          {
            services.tailscale =
              {
                enable = true;
                interfaceName = "ts0";
              }
              // lib.optionalAttrs (cfg.useRoutingFeatures != null) {
                useRoutingFeatures = cfg.useRoutingFeatures;
              }
              // lib.optionalAttrs (cfg.authKeySecretFile != null) {
                authKeyFile = config.vaultix.secrets.tailscaleAuthkey.path;
              }
              // lib.optionalAttrs (generatedUpFlags != [ ]) {
                extraUpFlags = generatedUpFlags;
              };

            networking.firewall = {
              allowedTCPPorts = [ 41641 ];
              allowedUDPPorts = [ 41641 ];
            };

            preservation.preserveAt = {
              "/nix/persistence" = {
                directories = [
                  "/var/lib/tailscale"
                ];
              };
            };
          }
          (lib.mkIf (cfg.authKeySecretFile != null) {
            vaultix.secrets.tailscaleAuthkey = {
              file = cfg.authKeySecretFile;
              owner = "tailscale";
              group = "tailscale";
            };
          })
        ];
    };
}
