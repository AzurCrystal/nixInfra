{ inputs, ... }:
{
  flake.modules.nixos.headplane =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.local.headplane;
      system = pkgs.stdenv.hostPlatform.system;
      headplanePackage = inputs.self.packages.${system}.headplane;
      headplaneAgentPackage = inputs.self.packages.${system}.headplane-agent;
      format = pkgs.formats.yaml { };
      controlPlaneUrl = config.local.infra.tailscale.controlPlaneUrl;

      settings = lib.recursiveUpdate config.services.headscale.settings {
        tls_cert_path = "/dev/null";
        tls_key_path = "/dev/null";
        policy.path = "/dev/null";
        dns.extra_records = [ ];
        oidc.client_secret_path = "";
      };

      headscaleConfig = format.generate "headscale.yml" settings;
      headplaneSettings =
        let
          upstreamSettings =
            lib.recursiveUpdate config.services.headplane.settings
              (lib.optionalAttrs (config.services.headplane.settings.integration ? agent) {
                integration.agent.executable_path =
                  "${config.services.headplane.settings.integration.agent.package}/bin/hp_agent";
              });

          strippedAgentPackage = lib.updateManyAttrsByPath [
            {
              path = [ "integration" "agent" ];
              update =
                old:
                lib.filterAttrs (
                  key: _value:
                  !(builtins.elem key [
                    "package"
                    "cache_path"
                  ])
                ) old;
            }
          ] upstreamSettings;

          strippedDisabledAgent =
            if cfg.agent.enable then
              strippedAgentPackage
            else
              lib.updateManyAttrsByPath [
                {
                  path = [ "integration" ];
                  update = old: lib.filterAttrs (key: _value: key != "agent") old;
                }
              ] strippedAgentPackage;

          strippedNulls = lib.filterAttrsRecursive (_key: value: value != null) strippedDisabledAgent;
        in
        if
          strippedNulls ? oidc
          && ((strippedNulls.oidc.issuer or "") == "" && (strippedNulls.oidc.client_id or "") == "")
        then
          builtins.removeAttrs strippedNulls [ "oidc" ]
        else
          strippedNulls;

      headplaneConfig = format.generate "headplane-config.yaml" headplaneSettings;
      cookieSecretPath =
        if cfg.cookieSecretFile != null then
          config.vaultix.secrets."headplaneServerCookieSecret".path
        else
          "/run/invalid-headplane-cookie-secret";
      preAuthKeyPath =
        if cfg.integrationPreAuthKeySecretFile != null then
          config.vaultix.secrets."headplaneIntegrationAgentPreAuthkeyPath".path
        else
          "/run/invalid-headplane-preauth-key";
    in
    {
      imports = [
        inputs.headplane.nixosModules.headplane
      ];

      config = {
        assertions = [
          {
            assertion = cfg.publicDomain != null;
            message = "local.headplane.publicDomain must be set when using the headplane feature.";
          }
          {
            assertion = cfg.cookieSecretFile != null;
            message = "local.headplane.cookieSecretFile must be set when using the headplane feature.";
          }
          {
            assertion = !cfg.agent.enable || cfg.integrationPreAuthKeySecretFile != null;
            message = "local.headplane.agent.enable=true requires local.headplane.integrationPreAuthKeySecretFile to be set.";
          }
        ];

        services.headplane = {
          enable = true;
          package = headplanePackage;
          settings = {
            server = {
              host = "127.0.0.1";
              port = 3000;
              cookie_secret_path = cookieSecretPath;
            };
            headscale = {
              url = controlPlaneUrl;
              config_path = "${headscaleConfig}";
            };
            integration.agent =
              {
                enabled = cfg.agent.enable;
                package = headplaneAgentPackage;
              }
              // lib.optionalAttrs cfg.agent.enable {
                pre_authkey_path = preAuthKeyPath;
              };
          };
        };

        environment.etc."headplane/config.yaml".source = lib.mkForce headplaneConfig;

        systemd.services.headplane.environment.HEADPLANE_CONFIG_PATH = headplaneConfig;

        preservation.preserveAt = {
          "/nix/persistence" = {
            directories = [
              "/var/lib/headplane"
            ];
          };
        };
      };
    };
}
