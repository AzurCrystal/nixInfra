{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    #FIXME multi instance, one forgejo server
    {
      local.forgejo = {
        publicDomain = config.local.infra.publicServices.forgejoHost;
        admin = {
          enable = true;
          passwordSecretFile = ../../../../private/secrets/router/forgejo-admin-password.age;
        };
      };

      # services.gitea-actions-runner = {
      #   instances.default = {
      #     url = "${srv.ROOT_URL}";
      #     tokenFile = config.vaultix.secrets.forgejo-actions-runner-token.path;
      #   };
      # };

      vaultix.secrets = {
        forgejo-actions-runner-token = {
          file = ../../../../private/secrets/router/forgejo-actions-runner-token.age;
        };
      };
    };
}
