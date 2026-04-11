{ inputs, ... }:

{
  flake-file.inputs = {
    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.modules.nixos.codex =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.systemPackages = [
        inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".codex"
            ];
          };
        };
      };
    };
}
