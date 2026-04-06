{ ... }:
{
  flake.modules.nixos.aiStack =
    {
      lib,
      config,
      ...
    }:
    let
      cfg = config.local.aiStack;
    in
    {
      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.newApiSecretFile != null;
            message = "local.aiStack.enable=true requires local.aiStack.newApiSecretFile to be set.";
          }
          {
            assertion = cfg.mcpMemorySecretFile != null;
            message = "local.aiStack.enable=true requires local.aiStack.mcpMemorySecretFile to be set.";
          }
          {
            assertion = cfg.lightragSecretFile != null;
            message = "local.aiStack.enable=true requires local.aiStack.lightragSecretFile to be set.";
          }
        ];
      };
    };
}
