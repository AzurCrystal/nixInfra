{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
      aliyunConfig = checksLib.configFor "aliyun";

      controlPlaneHost = aliyunConfig.local.infra.tailscale.controlPlaneHost;
      headplaneConfigPath = aliyunConfig.environment.etc."headplane/config.yaml".source;
      headscaleCompatConfigPath = aliyunConfig.services.headplane.settings.headscale.config_path;

      mkRenderedFileCheck =
        {
          name,
          file,
          requiredFixed ? [ ],
          forbiddenFixed ? [ ],
          requiredRegex ? [ ],
          forbiddenRegex ? [ ],
        }:
        pkgs.runCommand name { } ''
          file=${file}
          failed=0

          ${lib.concatMapStringsSep "\n" (
            pattern: ''
              if ! ${pkgs.gnugrep}/bin/grep -Fq -- ${lib.escapeShellArg pattern} "$file"; then
                echo "${name}: missing required text: ${pattern}" >&2
                failed=1
              fi
            ''
          ) requiredFixed}

          ${lib.concatMapStringsSep "\n" (
            pattern: ''
              if ${pkgs.gnugrep}/bin/grep -Fq -- ${lib.escapeShellArg pattern} "$file"; then
                echo "${name}: found forbidden text: ${pattern}" >&2
                failed=1
              fi
            ''
          ) forbiddenFixed}

          ${lib.concatMapStringsSep "\n" (
            pattern: ''
              if ! ${pkgs.gnugrep}/bin/grep -Eq -- ${lib.escapeShellArg pattern} "$file"; then
                echo "${name}: missing required pattern: ${pattern}" >&2
                failed=1
              fi
            ''
          ) requiredRegex}

          ${lib.concatMapStringsSep "\n" (
            pattern: ''
              if ${pkgs.gnugrep}/bin/grep -Eq -- ${lib.escapeShellArg pattern} "$file"; then
                echo "${name}: found forbidden pattern: ${pattern}" >&2
                failed=1
              fi
            ''
          ) forbiddenRegex}

          if [ "$failed" -ne 0 ]; then
            echo "--- ${name}: $file ---" >&2
            ${pkgs.coreutils}/bin/cat "$file" >&2
            exit 1
          fi

          mkdir "$out"
        '';

      pathBindingManifest = {
        headplaneConfigPath = headplaneConfigPath;
        serviceConfigPath = aliyunConfig.systemd.services.headplane.environment.HEADPLANE_CONFIG_PATH;
      };

      localResolutionManifest = {
        controlPlaneHost = controlPlaneHost;
        loopbackIPv4Hosts = aliyunConfig.networking.hosts."127.0.0.1" or [ ];
        loopbackIPv6Hosts = aliyunConfig.networking.hosts."::1" or [ ];
      };

      derpEndpointManifest = {
        expectedPublicIPv4 = aliyunConfig.local.infra.publicNodes.aliyun.ipv4;
        configuredPublicIPv4 = aliyunConfig.services.headscale.settings.derp.server.ipv4 or null;
        regionCode = aliyunConfig.services.headscale.settings.derp.server.region_code;
        regionId = aliyunConfig.services.headscale.settings.derp.server.region_id;
      };

      headplaneRenderedConfig = mkRenderedFileCheck {
        name = "aliyun-control-plane-headplane-config-shape";
        file = headplaneConfigPath;
        forbiddenFixed = [
          "cache_path:"
        ];
        forbiddenRegex =
          (lib.optionals (!aliyunConfig.local.headplane.agent.enable) [
            "^  agent:$"
          ])
          ++ (lib.optionals (
            ((aliyunConfig.services.headplane.settings.oidc.issuer or "") == "")
            && ((aliyunConfig.services.headplane.settings.oidc.client_id or "") == "")
          ) [
            "^oidc:$"
          ]);
      };

      headscaleCompatRenderedConfig = mkRenderedFileCheck {
        name = "aliyun-control-plane-headscale-compatible-config";
        file = headscaleCompatConfigPath;
        forbiddenFixed = [
          "extra_records: null"
          "client_secret_path: null"
        ];
        requiredFixed = [
          "ipv4: ${aliyunConfig.local.infra.publicNodes.aliyun.ipv4}"
        ];
      };
    in
    {
      checks = lib.mkIf checksLib.enabled {
        aliyun-control-plane-config-path-binding = checksLib.mkCheckedJsonCheck
          "aliyun-control-plane-config-path-binding"
          (pathBindingManifest.serviceConfigPath == pathBindingManifest.headplaneConfigPath)
          ''
            aliyun headplane service is not bound to the repo-rendered config path: ${
              builtins.toJSON pathBindingManifest
            }
          ''
          pathBindingManifest;

        aliyun-control-plane-local-resolution = checksLib.mkCheckedJsonCheck
          "aliyun-control-plane-local-resolution"
          (
            builtins.elem controlPlaneHost localResolutionManifest.loopbackIPv4Hosts
            && builtins.elem controlPlaneHost localResolutionManifest.loopbackIPv6Hosts
          )
          ''
            aliyun control-plane host is not resolved via loopback on the control-plane node: ${
              builtins.toJSON localResolutionManifest
            }
          ''
          localResolutionManifest;

        aliyun-control-plane-derp-public-endpoint = checksLib.mkCheckedJsonCheck
          "aliyun-control-plane-derp-public-endpoint"
          (
            derpEndpointManifest.configuredPublicIPv4 == derpEndpointManifest.expectedPublicIPv4
            && derpEndpointManifest.regionCode == "headscale"
            && derpEndpointManifest.regionId == 999
          )
          ''
            aliyun DERP public endpoint drift detected: ${builtins.toJSON derpEndpointManifest}
          ''
          derpEndpointManifest;

        aliyun-control-plane-headplane-config-shape = headplaneRenderedConfig;
        aliyun-control-plane-headscale-compatible-config = headscaleCompatRenderedConfig;
      };
    };
}
