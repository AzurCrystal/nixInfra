{ inputs, ... }:
{
  flake-file.inputs.inventory = {
    type = "path";
    path = "./private";
  };

  flake.modules.nixos.inventory =
    if inputs ? inventory then
      { ... }:
      {
        imports = [ inputs.inventory.nixosModules.default ];
      }
    else
      { ... }:
      { };
}
