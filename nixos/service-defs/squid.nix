_: {
  name = "Squid";
  icon = "services.not-available";
  nixos = {
    path = "services.squid";
    detailsFn = { cfg, ... }: {
      listen = {
        text = "${
          if cfg.proxyAddress == null then "0.0.0.0" else cfg.proxyAddress
        }:${toString cfg.proxyPort}";
      };
    };
  };
  test = {
    config = {
      services.squid = {
        enable = true;
        proxyAddress = "127.0.0.1";
        proxyPort = 3128;
      };
    };
    expect = {
      name = "Squid";
      details.listen = "127.0.0.1:3128";
    };
  };
}
