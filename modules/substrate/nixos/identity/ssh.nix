{
  flake.modules.nixos.ssh =
    { ... }:
    {
      services.openssh = {
        enable = true;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
        };
        hostKeys = [
          {
            type = "rsa";
            bits = 4096;
            path = "/nix/persistence/etc/ssh/ssh_host_rsa_key";
          }
          {
            type = "ed25519";
            path = "/nix/persistence/etc/ssh/ssh_host_ed25519_key";
          }
        ];
      };
    };
}
