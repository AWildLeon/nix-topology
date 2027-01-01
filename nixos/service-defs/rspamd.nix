_: {
  name = "Rspamd";
  icon = "services.not-available";
  nixos = {
    path = "services.rspamd";
  };
  test = {
    config = {
      services.rspamd = {
        enable = true;
      };
    };
    expect = {
      name = "Rspamd";
    };
  };
}
