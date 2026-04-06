{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };

      mkReverseProxyUpstreamCheck =
        hostName:
        let
          hostConfig = checksLib.configFor hostName;
          manifest = builtins.concatLists (
            lib.mapAttrsToList (
              vhostName: vhost:
              lib.mapAttrsToList (locationName: location: {
                inherit hostName vhostName locationName;
                domain = vhost.domain;
                proxyPass = location.proxyPass;
              }) vhost.locations
            ) (checksLib.reverseProxyVirtualHosts hostConfig)
          );

          badUpstreams = builtins.filter (entry: !(checksLib.isLocalProxyPass entry.proxyPass)) manifest;
        in
        checksLib.mkCheckedJsonCheck
          "${hostName}-reverse-proxy-upstreams-local"
          (badUpstreams == [ ])
          ''
            ${hostName} has reverse proxy upstreams that do not target local listeners: ${
              builtins.toJSON badUpstreams
            }
          ''
          manifest;
    in
    {
      checks = lib.mkIf checksLib.enabled (
        lib.listToAttrs (
          map (hostName: {
            name = "${hostName}-reverse-proxy-upstreams-local";
            value = mkReverseProxyUpstreamCheck hostName;
          }) checksLib.hostNames
        )
      );
    };
}
