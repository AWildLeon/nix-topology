_: {
  name = "Tailscale DERP";
  icon = "services.tailscale";
  nixos = {
    path = "services.tailscale.derper";
    infoFn = { cfg, ... }: cfg.domain;
  };
  test = {
    minimalConfig = {
      services.tailscale.derper = {
        enable = true;
        domain = "derp.example.com";
      };
    };
    config = {
      services.tailscale.derper = {
        enable = true;
        domain = "derp.example.com";
      };
    };
    expect = {
      name = "Tailscale DERP";
      info = "derp.example.com";
    };
  };
}
