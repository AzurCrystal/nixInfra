{ inputs, lib, ... }:
{
  flake.lib.checks = {
    primarySystem = "x86_64-linux";

    forPerSystem =
      { pkgs, system }:
      let
        hostNames = [
          "main"
          "router"
          "aliyun"
          "greencloud"
        ];
        configFor = name: inputs.self.nixosConfigurations.${name}.config;
        unsafePlain = builtins.unsafeDiscardStringContext;
      in
      {
        enabled = system == inputs.self.lib.checks.primarySystem;

        inherit
          configFor
          hostNames
          ;

        mkConfigEvalCheck =
          name:
          pkgs.writeText "eval-${name}" (
            unsafePlain (configFor name).system.build.toplevel.drvPath
          );

        mkRenderedTextCheck = name: text: pkgs.writeText name (unsafePlain text);

        mkCheckedJsonCheck =
          name: assertion: message: value:
          if assertion then
            pkgs.writeText name (unsafePlain (builtins.toJSON value))
          else
            abort message;

        mkVaultixCacheNonEmptyCheck =
          name: config:
          pkgs.runCommand "${name}-vaultix-cache-nonempty" { } ''
            bad="$(${pkgs.findutils}/bin/find ${config.vaultix.settings.cacheInStore} -type f -size 0c -printf '%P\n' || true)"

            if [ -n "$bad" ]; then
              echo "empty vaultix cache files detected for ${name}:" >&2
              printf '%s\n' "$bad" >&2
              exit 1
            fi

            mkdir "$out"
          '';

        routerDaeValidationContent = lib.replaceStrings
          [
            "@DAE_SUBSCRIPTION@"
            "@DAE_DIRECT_IP_SET@"
            "@DAE_DIRECT_MACS@"
          ]
          [
            "https://example.invalid/subscription"
            "1.1.1.1"
            "'00:00:00:00:00:00'"
          ]
          (builtins.readFile ../profiles/router/osSpecific/network/router.dae);

        reverseProxyVirtualHosts =
          config:
          lib.filterAttrs (_: host: host.enable) (
            lib.attrByPath [ "local" "reverseProxy" "virtualHosts" ] { } config
          );

        isLocalProxyPass =
          proxyPass:
          lib.any (prefix: lib.hasPrefix prefix proxyPass) [
            "http://localhost:"
            "http://127.0.0.1:"
            "http://[::1]:"
            "http://unix:"
            "http+unix://"
            "https://localhost:"
            "https://127.0.0.1:"
            "https://[::1]:"
          ];
      };
  };
}
