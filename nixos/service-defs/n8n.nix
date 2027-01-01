_: {
  name = "n8n";
  icon = "services.n8n";
  nixos = {
    path = "services.n8n";
    infoFn = { cfg, ... }: cfg.environment.N8N_EDITOR_BASE_URL or cfg.environment.WEBHOOK_URL or null;
  };
  test = {
    config = {
      services.n8n = {
        enable = true;
        environment.N8N_EDITOR_BASE_URL = "https://n8n.example.com";
      };
    };
    expect = {
      name = "n8n";
      info = "https://n8n.example.com";
    };
  };
}
