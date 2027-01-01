{ lib }:
let
  inherit (lib) mkIf;
in
{
  name = "Minecraft";
  icon = "services.minecraft";
  nixos = {
    path = "services.minecraft-server";
    detailsFn =
      { cfg, ... }:
      mkIf cfg.openFirewall {
        listen = {
          text = "0.0.0.0:${toString (cfg.serverProperties.server-port or 25565)}";
        };
      };
  };
  test = {
    config = {
      services.minecraft-server = {
        enable = true;
        eula = true;
        openFirewall = true;
        declarative = true;
        serverProperties.server-port = 25565;
      };
    };
    expect = {
      name = "Minecraft";
      details.listen = "0.0.0.0:25565";
    };
  };
}
