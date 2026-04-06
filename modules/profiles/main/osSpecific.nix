{
  flake.modules.nixos.main =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      userName = config.local.identity.username;
    in
    {
      vaultix.settings.hostPubkey = config.local.infra.hostPubkeys.main;

      vaultix.secrets = {
        u2f_pam = {
          file = ../../../private/secrets/main/u2f.age;
        };
      };

      networking.hostId = "76eff9fd";
      networking.networkmanager.enable = true;
      users.users.${userName} = {
        shell = lib.mkForce pkgs.zsh;
        extraGroups = [ "networkmanager" ];
      };
      networking.useDHCP = false;

      security.pam.u2f.settings.authfile = config.vaultix.secrets.u2f_pam.path;

      environment.systemPackages = with pkgs; [
        just
      ] ++ [
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}."bmad-method"
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.forgejo-mcp
      ];
    };

}
