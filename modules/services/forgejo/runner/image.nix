{ inputs, ... }:
{
  flake.modules.nixos.forgejo =
    {
      config,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.self.modules.nixos.podman ];

      config = {
        systemd.services.forgejo-runner-nix-image = {
          wantedBy = [ "multi-user.target" ];
          after = [ "podman.service" ];
          requires = [ "podman.service" ];
          path = [
            config.virtualisation.podman.package
            pkgs.gnutar
            pkgs.shadow
            pkgs.getent
          ];
          script = ''
            set -eux -o pipefail
            mkdir -p etc/nix

            touch etc/passwd etc/group
            groupid=$(cut -d: -f3 < <(getent group nixuser))
            userid=$(cut -d: -f3 < <(getent passwd nixuser))
            groupadd --prefix $(pwd) --gid "$groupid" nixuser
            emptypassword='$6$1ero.LwbisiU.h3D$GGmnmECbPotJoPQ5eoSTD6tTjKnSWZcjHoVTkxFLZP17W9hRi/XkmCiAMOfWruUwy8gMjINrBMNODc7cYEo4K.'
            useradd --prefix $(pwd) -p "$emptypassword" -m -d /tmp -u "$userid" -g "$groupid" -G nixuser nixuser

            cat <<NIX_CONFIG > etc/nix/nix.conf
            accept-flake-config = true
            experimental-features = nix-command flakes
            NIX_CONFIG

            cat <<NSSWITCH > etc/nsswitch.conf
            passwd:    files mymachines systemd
            group:     files mymachines systemd
            shadow:    files

            hosts:     files mymachines dns myhostname
            networks:  files

            ethers:    files
            services:  files
            protocols: files
            rpc:       files
            NSSWITCH

            tar -cv . | tar -tvf -
            tar -cv . | podman import - forgejo-runner-nix
          '';
          serviceConfig = {
            RuntimeDirectory = "gitea-runner-nix-image";
            WorkingDirectory = "/run/gitea-runner-nix-image";
            Type = "oneshot";
            RemainAfterExit = true;
          };
        };

        users.users.nixuser = {
          group = "nixuser";
          description = "Used for running nix ci jobs";
          home = "/var/empty";
          isSystemUser = true;
        };

        users.groups.nixuser = { };
      };
    };
}
