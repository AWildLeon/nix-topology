{ lib }:
let
  inherit (lib) mkIf;
in
{
  name = "FlareSolverr";
  icon = "services.flaresolverr";
  nixos = {
    path = "services.flaresolverr";
    detailsFn =
      { cfg, ... }:
      mkIf cfg.openFirewall {
        listen = {
          text = "0.0.0.0:${toString cfg.port}";
        };
      };
  };
  test = {
    config = {
      services.flaresolverr = {
        enable = true;
        openFirewall = true;
      };
    };
    expect = {
      name = "FlareSolverr";
      details.listen = "0.0.0.0:8191";
    };
  };
}
