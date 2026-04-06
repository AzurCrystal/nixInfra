{ ... }:
{
  flake.modules.nixos.acme =
    { lib, config, ... }:
    {
      security.acme = {
        acceptTerms = true;
        defaults = {
          email = lib.mkDefault "acme@${config.local.infra.domains.intlZone}";
          # DNS Provider specific config in specific profile
          # dnsPropagationCheck = false;
        };
      };
    };
}
