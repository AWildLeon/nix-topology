_: {
  name = "Zabbix Server";
  icon = "services.zabbix-server";
  nixos = {
    path = "services.zabbixServer";
    detailsFn = { cfg, ... }: {
      listen = {
        text = "${cfg.listen.ip}:${toString cfg.listen.port}";
      };
    };
  };
  test = {
    config = {
      services.zabbixServer = {
        enable = true;
        listen = {
          ip = "127.0.0.1";
          port = 10051;
        };
      };
    };
    expect = {
      name = "Zabbix Server";
      details.listen = "127.0.0.1:10051";
    };
  };
}
