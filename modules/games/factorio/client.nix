{ inputs, ... }:

{
  flake-file.inputs = {
    nixpkgs-factorio = {
      url = "github:NixOS/nixpkgs/93b0edf10f18bdcdac96e00919e171ecd8743f47";
    };
  };

  flake.modules.nixos.factorio =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
      pkgs-factorio = import inputs.nixpkgs-factorio {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
    in
    {
      environment.systemPackages = [
        pkgs-factorio.factorio-space-age
      ];

      system.extraDependencies = [
        pkgs-factorio.factorio.src
        pkgs-factorio.factorio-space-age.src
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".factorio"
            ];
          };
        };
      };
    };
}
