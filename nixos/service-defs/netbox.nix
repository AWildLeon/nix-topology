_: {
  name = "NetBox";
  icon = "services.netbox";
  nixos = {
    path = "services.netbox";
    detailsFn = { cfg, ... }: {
      listen = {
        text =
          # Newer nixpkgs replaced `listenAddress`, `port` and `unixSocket` with `bind`
          if cfg ? bind then
            toString cfg.bind
          else if cfg.unixSocket != null then
            "unix:${cfg.unixSocket}"
          else
            "${cfg.listenAddress}:${toString cfg.port}";
      };
    };
  };
  test = {
    config = { options, ... }: {
      services.netbox = {
        enable = true;
        secretKeyFile = "/dev/null";
      }
      // (
        if options.services.netbox ? bind then
          { bind = "127.0.0.1:8001"; }
        else
          {
            listenAddress = "127.0.0.1";
            port = 8001;
          }
      );
    };
    expect = {
      name = "NetBox";
      details.listen = "127.0.0.1:8001";
    };
  };
}
