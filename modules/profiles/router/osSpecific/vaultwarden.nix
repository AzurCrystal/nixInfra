{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    {
      local.vaultwarden = {
        publicDomain = "pw.${config.local.infra.primaryDomain}";
        environmentSecretFile = ../../../../private/secrets/router/vaultwarden.age;
      };
    };
}
