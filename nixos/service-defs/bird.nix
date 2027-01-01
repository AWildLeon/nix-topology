_: {
  name = "BIRD";
  icon = "devices.router";
  nixos = {
    path = "services.bird";
  };
  test = {
    config = {
      services.bird = {
        enable = true;
        config = "";
      };
    };
    expect = {
      name = "BIRD";
    };
  };
}
