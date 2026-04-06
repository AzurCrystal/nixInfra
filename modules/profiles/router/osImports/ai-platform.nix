{ inputs, ... }:
{
  flake.modules.nixos.router.imports = with inputs.self.modules.nixos; [
    napcatAstrbot
    neo4j
  ];
}
