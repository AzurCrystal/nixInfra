{
  flake.modules.nixos.ntp =
    { ... }:
    {
      services.timesyncd.enable = false;

      services.chrony = {
        enable = true;
        servers = [
          "ntp.aliyun.com"
        ];
      };
    };
}
