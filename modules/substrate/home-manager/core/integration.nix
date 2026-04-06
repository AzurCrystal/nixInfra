{ inputs, ... }:

{
  flake-file.inputs = {
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.modules.nixos.homeManager =
    { config, ... }:
    let
      identity = config.local.identity;
      nodeName = config.local.node.name;
      hasNodeHomeModule = builtins.hasAttr nodeName inputs.self.modules.homeManager;
      nodeHomeModule =
        if hasNodeHomeModule then inputs.self.modules.homeManager.${nodeName} else { };
    in
    {
      assertions = [
        {
          assertion = hasNodeHomeModule;
          message = "nixos.homeManager requires flake.modules.homeManager.${nodeName} to exist for this node.";
        }
      ];

      imports = [
        inputs.home-manager.nixosModules.home-manager
      ];

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${identity.username}.imports = with inputs.self.modules; [
          homeManager.core
          nodeHomeModule
        ];
      };
    };

  flake.modules.homeManager.core =
    { lib, osConfig, ... }:
    let
      identity = osConfig.local.identity;
    in
    {
      home = {
        username = identity.username;
        homeDirectory = identity.homeDirectory;

        stateVersion = lib.mkDefault "25.11";
      };

      programs.home-manager.enable = true;
    };

}
