_: {
  name = "Postfix";
  icon = "services.postfix";
  nixos = {
    path = "services.postfix";
    infoFn = { cfg, ... }: cfg.settings.main.myhostname or null;
  };
  test = {
    config = {
      services.postfix = {
        enable = true;
        settings.main.myhostname = "mail.example.com";
      };
    };
    expect = {
      name = "Postfix";
      info = "mail.example.com";
    };
  };
}
