_: {
  name = "Headplane";
  icon = "services.headplane";
  nixos = {
    path = "services.headplane";
    detailsFn = { cfg, ... }: {
      listen = {
        text = "${cfg.settings.server.host}:${toString cfg.settings.server.port}";
      };
    };
  };
  test = {
    config = {
      services.headplane = {
        enable = true;
        settings.server = {
          host = "127.0.0.1";
          port = 3000;
        };
      };
    };
    expect = {
      name = "Headplane";
      details.listen = "127.0.0.1:3000";
    };
  };
}
