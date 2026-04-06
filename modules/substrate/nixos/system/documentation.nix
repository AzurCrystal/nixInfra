{
  flake.modules.nixos.doc =
    { ... }:
    {
      documentation = {
        enable = false;
        doc.enable = false;
        info.enable = false;
      };
    };
}
