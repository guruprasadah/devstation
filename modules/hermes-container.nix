{ config, constants, ... }:

let
  home = config.users.users.${constants.username}.home;
in
{
  sops.secrets."hermes-env" = {
    sopsFile = ../secrets/hermes.yaml;
    restartUnits = [ "docker-hermes.service" ];
  };

  virtualisation.oci-containers = {
    backend = "docker";

    containers.hermes = {
      image = "nousresearch/hermes-agent:latest";
      autoStart = true;
      cmd = [ "gateway" "run" ];

      volumes = [ "${home}/.hermes:/opt/data" ];

      environment = {
        HERMES_UID = "1000";
        HERMES_GID = "100";
      };

      # The sops secret is an env file with DEEPINFRA_API_KEY and the
      # WhatsApp settings. Pass it at container creation so Hermes reads
      # them from the process environment.
      extraOptions = [
        "--env-file"
        config.sops.secrets."hermes-env".path
      ];
    };
  };
}
