{ config, ... }:

{
  sops.defaultSopsFile = ../secrets/vaultwarden.yaml;
  sops.secrets.cloudflared-credentials = {
    restartUnits = [ "cloudflared-tunnel-vaultwarden.service" ];
  };
  sops.secrets.vaultwarden-env = {
    restartUnits = [ "vaultwarden.service" ];
  };

  services.vaultwarden = {
    enable = true;
    domain = "vaultwarden.guruprasadah.me";
    backupDir = "/var/backup/vaultwarden";
    environmentFile = [ config.sops.secrets.vaultwarden-env.path ];
    config = {
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;
      SIGNUPS_ALLOWED = false;
      ENABLE_WEBSOCKET = true;
      SMTP_HOST = "smtp.gmail.com";
      SMTP_PORT = 587;
      SMTP_SECURITY = "starttls";
      SMTP_FROM_NAME = "Vaultwarden";
    };
  };

  services.cloudflared = {
    enable = true;
    tunnels.vaultwarden = {
      credentialsFile = config.sops.secrets.cloudflared-credentials.path;
      ingress."vaultwarden.guruprasadah.me" = "http://127.0.0.1:8222";
      default = "http_status:404";
    };
  };
}
