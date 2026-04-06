## REF https://github.com/vic/vix/blob/f31e8a10fd4dc69980d661bbd610f4aa551fbbb0/modules/community/lib/%2Bmk-os.nix

{ inputs, lib, ... }:

let
  flake.lib.mkOS = {
    inherit mkNixOS;

    inherit linux wsl;
  };

  linux = mkNixOS "x86_64-linux" "nixos";
  wsl = mkNixOS "x86_64-linux" "wsl";

  mkNixOS =
    system: cls: name:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit inputs;
      };
      modules = [
        # class specific
        inputs.self.modules.nixos.${cls}
        # system specific
        inputs.self.modules.nixos.${system}
        # profile specific
        inputs.self.modules.nixos.${name}
        {
          options.local.node.name = lib.mkOption {
            type = lib.types.str;
            description = ''
              Repository-local node identifier used for composition.
              This value is allowed to differ from `networking.hostName`.
            '';
          };

          config = {
            local.node.name = lib.mkDefault name;
            networking.hostName = lib.mkDefault name;
            nixpkgs.hostPlatform = lib.mkDefault system;
            system.stateVersion = lib.mkDefault "25.05";
          };
        }
      ];
    };
in
{
  inherit flake;
}
