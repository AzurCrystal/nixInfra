{ ... }:
let
  templatePath = "/run/vaultix/operator-ssh-hosts.conf";
in
{
  flake.modules = {
    nixos.main =
      { config, lib, ... }:
      let
        userName = config.local.identity.username;
        sshTargets = config.local.infra.privateConnectivity.sshTargets;
        targetNames = builtins.attrNames sshTargets;
        secretNames = lib.unique (map (name: sshTargets.${name}.secretName) targetNames);
        secretFile = name: "${toString ./.}/../../../private/secrets/main/private-connectivity/${name}.age";
        hasSecret = name: builtins.pathExists (secretFile name);
        hasAnySecret = builtins.any hasSecret secretNames;
        hasAllSecrets = builtins.all hasSecret secretNames;
        missingSecretNames = builtins.filter (name: !(hasSecret name)) secretNames;
        secretPath = name: builtins.path {
          path = secretFile name;
          name = "${name}.age";
        };
        templateContent = lib.concatStringsSep "\n\n" (
          map (
            name:
            let
              target = sshTargets.${name};
              maybePortLine =
                if target.port == 22 then
                  ""
                else
                  "\n  Port ${toString target.port}";
            in
            ''
              Host ${name}
                HostName ${config.vaultix.placeholder.${target.secretName}}
                User ${target.user}${maybePortLine}
            ''
          ) targetNames
        );
      in
      {
        config = lib.mkMerge [
          {
            assertions =
              lib.optional (targetNames != [ ]) {
                assertion = hasAllSecrets || !hasAnySecret;
                message = ''
                  main private connectivity expects all configured host secrets to exist together.
                  Missing secrets: ${builtins.concatStringsSep ", " missingSecretNames}
                '';
              };
          }
          (lib.mkIf (targetNames != [ ] && hasAllSecrets) {
            vaultix.secrets = lib.genAttrs secretNames (name: {
              file = secretPath name;
            });

            vaultix.templates.operator-ssh-hosts = {
              name = builtins.baseNameOf templatePath;
              owner = userName;
              group = "users";
              mode = "0400";
              content = templateContent;
            };
          })
        ];
      };

    homeManager.main =
      { lib, osConfig, ... }:
      let
        targetNames = builtins.attrNames osConfig.local.infra.privateConnectivity.sshTargets;
        secretNames = lib.unique (
          map (name: osConfig.local.infra.privateConnectivity.sshTargets.${name}.secretName) targetNames
        );
        secretFile = name: "${toString ./.}/../../../private/secrets/main/private-connectivity/${name}.age";
        hasAllSecrets = builtins.all (name: builtins.pathExists (secretFile name)) secretNames;
      in
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          includes = lib.optionals (targetNames != [ ] && hasAllSecrets) [ templatePath ];

          matchBlocks."*" = {
            forwardAgent = false;
            addKeysToAgent = "no";
            compression = false;
            serverAliveInterval = 0;
            serverAliveCountMax = 3;
            hashKnownHosts = false;
            userKnownHostsFile = "~/.ssh/known_hosts";
            controlMaster = "no";
            controlPath = "~/.ssh/master-%r@%n:%p";
            controlPersist = "no";
          };
        };
      };
  };
}
