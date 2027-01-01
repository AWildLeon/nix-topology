_: {
  name = "OpenVPN";
  icon = "services.openvpn";
  nixos = {
    path = "services.openvpn.servers";
    instances = true;
    # Servers don't have an enable option
    enabled = _: true;
    nameFn = { instance, ... }: "OpenVPN '${instance}'";
  };
  test = {
    instance = "office";
    config = {
      services.openvpn.servers.office.config = "";
    };
    expect = {
      name = "OpenVPN 'office'";
    };
  };
}
