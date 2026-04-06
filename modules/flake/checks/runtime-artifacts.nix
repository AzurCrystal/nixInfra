{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
      mkVaultixCacheCheck = hostName:
        checksLib.mkVaultixCacheNonEmptyCheck hostName (checksLib.configFor hostName);

      generatedFlakeSynced = pkgs.runCommand "generated-flake-synced" { } ''
        cp -R ${inputs.self} repo
        chmod -R +w repo
        cp repo/flake.nix repo/flake.nix.before

        cd repo
        ${inputs.self.apps.${system}.write-flake.program}

        ${pkgs.diffutils}/bin/diff -u flake.nix.before flake.nix
        mkdir "$out"
      '';
    in
    {
      checks = lib.mkIf checksLib.enabled (
        {
          generated-flake-synced = generatedFlakeSynced;
        }
        // lib.listToAttrs (
          map (hostName: {
            name = "${hostName}-vaultix-cache-nonempty";
            value = mkVaultixCacheCheck hostName;
          }) checksLib.hostNames
        )
      );
    };
}
