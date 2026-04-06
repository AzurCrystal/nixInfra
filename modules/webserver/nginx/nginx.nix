{ ... }:
{
  flake.modules.nixos.nginx =
    { ... }:
    {
      services.nginx = {
        enable = true;
        recommendedGzipSettings = true;
        recommendedOptimisation = true;
        recommendedTlsSettings = true;
        eventsConfig = "use epoll; multi_accept on;";
      };
    };
}
