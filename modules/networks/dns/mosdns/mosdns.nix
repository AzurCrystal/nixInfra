{
  flake.modules.nixos.mosdns =
    { ... }:
    {
      local.services.mosdns = {
        enable = true;
      };
    };
}
