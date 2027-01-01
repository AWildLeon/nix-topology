_: {
  name = "Technitium DNS Server";
  icon = "services.technitium-dns-server";
  nixos = {
    path = "services.technitium-dns-server";
  };
  test = {
    config = {
      services.technitium-dns-server = {
        enable = true;
      };
    };
    expect = {
      name = "Technitium DNS Server";
    };
  };
}
