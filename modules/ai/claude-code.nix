{ inputs, ... }:
{
  flake-file.inputs = {
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.lib.nixCacheProfiles."claude-code" = {
    extraSubstituters = [
      "https://claude-code.cachix.org"
    ];
    extraTrustedPublicKeys = [
      "claude-code.cachix.org-1:YeXf2aNu7UTX8Vwrze0za1WEDS+4DuI2kVeWEE4fsRk="
    ];
  };

  flake.modules.nixos.claude =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      local.nix.cacheProfiles = [ "claude-code" ];

      nixpkgs.overlays = [
        inputs.claude-code.overlays.default
      ];

      imports = with inputs.self.modules.nixos; [
        mcp
      ];

      environment.systemPackages = [
        pkgs.claude-code-bun
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".claude"
            ];
            files = [
              ".claude.json"
            ];
          };
        };
      };
    };
}
