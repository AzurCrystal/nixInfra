{ inputs, ... }:
{
  flake.modules.nixos.imApps.imports = with inputs.self.modules.nixos; [
    qq
    telegram
    wechat
    teamspeak
  ];

  flake.modules.homeManager.imApps.imports = with inputs.self.modules.homeManager; [
    qq
    telegram
    wechat
    teamspeak
  ];
}
