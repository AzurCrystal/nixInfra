{
  flake.modules.nixos.desktop =
    { ... }:
    {
      services.libinput.enable = true;
    };
}
