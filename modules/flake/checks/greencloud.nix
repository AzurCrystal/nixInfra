{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
      greencloudConfig = checksLib.configFor "greencloud";

      dokuwikiContainer =
        greencloudConfig.virtualisation.oci-containers.containers.dokuwiki or { };
      dokuwikiVirtualHost =
        greencloudConfig.local.reverseProxy.virtualHosts.dokuwiki or { };
      dokuwikiManifest = {
        domain = dokuwikiVirtualHost.domain or null;
        expectedDomain = greencloudConfig.local.infra.publicServices.wikiHost;
        proxyPass = (dokuwikiVirtualHost.locations or { })."/".proxyPass or null;
        expectedProxyPass = "http://localhost:8000";
        containerPorts = dokuwikiContainer.ports or [ ];
        expectedContainerPorts = [ "8000:80" ];
      };
      dokuwikiPublicIdentityOk =
        dokuwikiManifest.domain == dokuwikiManifest.expectedDomain
        && dokuwikiManifest.proxyPass == dokuwikiManifest.expectedProxyPass
        && dokuwikiManifest.containerPorts == dokuwikiManifest.expectedContainerPorts;

      ens3Addresses =
        lib.attrByPath
          [
            "networking"
            "interfaces"
            "ens3"
            "ipv4"
            "addresses"
          ]
          [ ]
          greencloudConfig;
      greencloudIpv4Manifest = {
        interface = "ens3";
        configuredIPv4 =
          if ens3Addresses != [ ] then
            (lib.head ens3Addresses).address
          else
            null;
        expectedIPv4 = greencloudConfig.local.infra.publicNodes.greencloud.ipv4;
        defaultGatewayAddress = greencloudConfig.networking.defaultGateway.address or null;
        expectedDefaultGatewayAddress = greencloudConfig.local.infra.publicNodes.greencloud.gatewayIpv4;
        defaultGatewayInterface = greencloudConfig.networking.defaultGateway.interface or null;
        expectedDefaultGatewayInterface = "ens3";
      };
      greencloudIpv4BindingOk =
        greencloudIpv4Manifest.configuredIPv4 == greencloudIpv4Manifest.expectedIPv4
        && greencloudIpv4Manifest.defaultGatewayAddress
        == greencloudIpv4Manifest.expectedDefaultGatewayAddress
        && greencloudIpv4Manifest.defaultGatewayInterface
        == greencloudIpv4Manifest.expectedDefaultGatewayInterface;
    in
    {
      checks = lib.mkIf checksLib.enabled {
        greencloud-dokuwiki-public-identity = checksLib.mkCheckedJsonCheck
          "greencloud-dokuwiki-public-identity"
          dokuwikiPublicIdentityOk
          ''
            greencloud dokuwiki public identity drift detected: ${
              builtins.toJSON dokuwikiManifest
            }
          ''
          dokuwikiManifest;

        greencloud-public-node-ipv4-binding = checksLib.mkCheckedJsonCheck
          "greencloud-public-node-ipv4-binding"
          greencloudIpv4BindingOk
          ''
            greencloud public IPv4 binding drift detected: ${
              builtins.toJSON greencloudIpv4Manifest
            }
          ''
          greencloudIpv4Manifest;
      };
    };
}
