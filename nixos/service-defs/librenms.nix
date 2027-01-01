_: {
  name = "LibreNMS";
  icon = "services.librenms";
  nixos = {
    path = "services.librenms";
    infoFn = { cfg, ... }: cfg.hostname;
  };
  test = {
    config = {
      services.librenms = {
        enable = true;
        hostname = "librenms.example.com";
      };
    };
    expect = {
      name = "LibreNMS";
      info = "librenms.example.com";
    };
  };
}
