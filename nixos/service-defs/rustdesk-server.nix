_: {
  name = "RustDesk Server";
  icon = "services.rustdesk-server";
  nixos = {
    path = "services.rustdesk-server";
  };
  test = {
    config = {
      services.rustdesk-server = {
        enable = true;
        signal.relayHosts = [ "rustdesk.example.com" ];
      };
    };
    expect = {
      name = "RustDesk Server";
    };
  };
}
