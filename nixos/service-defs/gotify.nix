{ lib }:
let
  inherit (lib) mkIf;
in
{
  name = "Gotify";
  icon = "services.gotify";
  nixos = {
    path = "services.gotify";
    detailsFn =
      { cfg, ... }:
      let
        address = cfg.environment.GOTIFY_SERVER_LISTENADDR or "0.0.0.0";
        port = cfg.environment.GOTIFY_SERVER_PORT or null;
      in
      {
        listen = mkIf (port != null) { text = "${address}:${toString port}"; };
      };
  };
  test = {
    config = {
      services.gotify = {
        enable = true;
        environment = {
          GOTIFY_SERVER_LISTENADDR = "127.0.0.1";
          GOTIFY_SERVER_PORT = 8080;
        };
      };
    };
    expect = {
      name = "Gotify";
      details.listen = "127.0.0.1:8080";
    };
  };
}
