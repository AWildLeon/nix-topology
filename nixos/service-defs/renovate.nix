_: {
  name = "Renovate";
  icon = "services.renovate";
  nixos = {
    path = "services.renovate";
  };
  test = {
    config = {
      services.renovate = {
        enable = true;
      };
    };
    expect = {
      name = "Renovate";
    };
  };
}
