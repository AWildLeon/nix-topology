_: {
  name = "ddclient";
  icon = "services.ddclient";
  nixos = {
    path = "services.ddclient";
    infoFn = { cfg, ... }: toString cfg.domains;
  };
  test = {
    config = {
      services.ddclient = {
        enable = true;
        domains = [ "home.example.com" ];
      };
    };
    expect = {
      name = "ddclient";
      info = "home.example.com";
    };
  };
}
