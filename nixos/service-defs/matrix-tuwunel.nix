{ lib }:
let
  inherit (lib) concatMap mkIf toList;
in
{
  name = "Matrix (Tuwunel)";
  icon = "services.matrix";
  nixos = {
    path = "services.matrix-tuwunel";
    infoFn = { cfg, ... }: cfg.settings.global.server_name;
    detailsFn = { cfg, ... }: {
      listen = mkIf ((cfg.settings.global.address or null) != null) {
        text = toString (
          concatMap (address: map (port: "${address}:${toString port}") (toList cfg.settings.global.port)) (
            toList cfg.settings.global.address
          )
        );
      };
    };
  };
  test = {
    minimalConfig = {
      services.matrix-tuwunel = {
        enable = true;
        settings.global.server_name = "example.com";
      };
    };
    config = {
      services.matrix-tuwunel = {
        enable = true;
        settings.global = {
          server_name = "example.com";
          address = [ "127.0.0.1" ];
          port = [ 6167 ];
        };
      };
    };
    expect = {
      name = "Matrix (Tuwunel)";
      info = "example.com";
      details.listen = "127.0.0.1:6167";
    };
  };
}
