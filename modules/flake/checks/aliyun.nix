{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
      aliyunConfig = checksLib.configFor "aliyun";

      controlPlaneIdentityManifest = {
        headscale = {
          publicDomain = aliyunConfig.local.headscale.publicDomain;
          expectedPublicDomain = aliyunConfig.local.infra.tailscale.controlPlaneHost;
          serverUrl = aliyunConfig.services.headscale.settings.server_url;
          expectedServerUrl = aliyunConfig.local.infra.tailscale.controlPlaneUrl;
          reverseProxyDomain = aliyunConfig.local.reverseProxy.virtualHosts.headscale.domain;
          reverseProxyProxyPass =
            aliyunConfig.local.reverseProxy.virtualHosts.headscale.locations."/".proxyPass;
          expectedProxyPass = "http://localhost:${toString aliyunConfig.services.headscale.port}";
        };

        headplane = {
          publicDomain = aliyunConfig.local.headplane.publicDomain;
          expectedPublicDomain = aliyunConfig.local.infra.publicServices.headplaneHost;
          headscaleUrl = aliyunConfig.services.headplane.settings.headscale.url;
          expectedHeadscaleUrl = aliyunConfig.local.infra.tailscale.controlPlaneUrl;
          reverseProxyDomain = aliyunConfig.local.reverseProxy.virtualHosts.headplane.domain;
          reverseProxyProxyPass =
            aliyunConfig.local.reverseProxy.virtualHosts.headplane.locations."/".proxyPass;
          expectedProxyPass =
            "http://localhost:${toString aliyunConfig.services.headplane.settings.server.port}";
        };

        planarally = {
          publicDomain = aliyunConfig.local.services.planarally.nginx.domain;
          expectedPublicDomain = aliyunConfig.local.infra.publicServices.planarallyHost;
          reverseProxyDomain = aliyunConfig.local.reverseProxy.virtualHosts.planarally.domain;
          reverseProxyProxyPass =
            aliyunConfig.local.reverseProxy.virtualHosts.planarally.locations."/".proxyPass;
          expectedProxyPass = "http://localhost:${toString aliyunConfig.local.services.planarally.port}";
        };
      };

      controlPlaneIdentityOk =
        let
          headscale = controlPlaneIdentityManifest.headscale;
          headplane = controlPlaneIdentityManifest.headplane;
          planarally = controlPlaneIdentityManifest.planarally;
        in
        headscale.publicDomain == headscale.expectedPublicDomain
        && headscale.serverUrl == headscale.expectedServerUrl
        && headscale.reverseProxyDomain == headscale.expectedPublicDomain
        && headscale.reverseProxyProxyPass == headscale.expectedProxyPass
        && headplane.publicDomain == headplane.expectedPublicDomain
        && headplane.headscaleUrl == headplane.expectedHeadscaleUrl
        && headplane.reverseProxyDomain == headplane.expectedPublicDomain
        && headplane.reverseProxyProxyPass == headplane.expectedProxyPass
        && planarally.publicDomain == planarally.expectedPublicDomain
        && planarally.reverseProxyDomain == planarally.expectedPublicDomain
        && planarally.reverseProxyProxyPass == planarally.expectedProxyPass;
    in
    {
      checks = lib.mkIf checksLib.enabled {
        aliyun-control-plane-public-identity = checksLib.mkCheckedJsonCheck
          "aliyun-control-plane-public-identity"
          controlPlaneIdentityOk
          ''
            aliyun public control-plane identity drift detected: ${
              builtins.toJSON controlPlaneIdentityManifest
            }
          ''
          controlPlaneIdentityManifest;
      };
    };
}
