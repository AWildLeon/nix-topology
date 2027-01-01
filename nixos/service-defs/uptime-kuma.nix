_: {
  name = "Uptime Kuma";
  icon = "services.uptime-kuma";
  nixos = {
    path = "services.uptime-kuma";
    detailsFn = { cfg, ... }: {
      listen = {
        text = "${cfg.settings.HOST or "127.0.0.1"}:${toString cfg.settings.PORT or 3001}";
      };
    };
  };
  test = {
    config = {
      services.uptime-kuma = {
        enable = true;
        settings = {
          HOST = "127.0.0.1";
          PORT = "3001";
        };
      };
    };
    expect = {
      name = "Uptime Kuma";
      details.listen = "127.0.0.1:3001";
    };
  };
}
