_: {
  name = "LiveKit";
  icon = "services.livekit";
  nixos = {
    path = "services.livekit";
    detailsFn = { cfg, ... }: {
      listen = {
        text = "0.0.0.0:${toString cfg.settings.port}";
      };
    };
  };
  test = {
    config = {
      services.livekit = {
        enable = true;
        keyFile = "/dev/null";
        settings.port = 7880;
      };
    };
    expect = {
      name = "LiveKit";
      details.listen = "0.0.0.0:7880";
    };
  };
}
