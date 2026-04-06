{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
    in
    {
      checks = lib.mkIf checksLib.enabled (
        lib.listToAttrs (
          map (hostName: {
            name = "nixos-${hostName}-eval";
            value = checksLib.mkConfigEvalCheck hostName;
          }) checksLib.hostNames
        )
      );
    };
}
