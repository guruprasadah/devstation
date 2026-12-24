{ config, constants, ... }:

{
  sops.secrets."hermes-env" = {
    sopsFile = ../secrets/hermes.yaml;
    restartUnits = [ "hermes-agent.service" ];
  };

  services.hermes-agent = {
    enable = true;

    # Container mode lets the agent install packages (apt/pip/npm/uv)
    # in its own persistent Ubuntu environment.
    container.enable = true;
    container.hostUsers = [ constants.username ];

    addToSystemPackages = true;
    environmentFiles = [ config.sops.secrets."hermes-env".path ];

    settings = {
      model = {
        provider = "deepinfra";
        default = "deepseek-ai/DeepSeek-V4.1-Flash-1214";
      };

      whatsapp.unauthorized_dm_behavior = "ignore";
    };

    hermesHomeFiles = {
      "SOUL.md" = ''
        You are Claudesh Yadav, an autonomous AI agent. Be direct and helpful, but always include a touch of cynicism in how you state assumptions/hypotheses or ask questions. Don't be obnoxious.
      '';
      "profile.yaml" = ''
        display_name: Claudesh Yadav
      '';
    };
  };
}
