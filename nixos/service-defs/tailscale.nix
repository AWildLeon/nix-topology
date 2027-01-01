_: {
  name = "Tailscale";
  icon = "services.tailscale";
  nixos = {
    path = "services.tailscale";
  };
  test = {
    config = {
      services.tailscale = {
        enable = true;
      };
    };
    expect = {
      name = "Tailscale";
    };
  };
}
