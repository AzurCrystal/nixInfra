{ inputs, ... }:
let
  inherit (inputs.self.lib.mkOS)
    linux
    # wsl
    ;

in
{
  flake.nixosConfigurations = {
    main = linux "main";
    router = linux "router";
    aliyun = linux "aliyun";
    greencloud = linux "greencloud";
  };
}
