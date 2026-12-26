{ self, inputs, constants, config, ... }:
{
  imports = [
    ../modules/common.nix
    ../modules/nixpkgs.nix
    ../modules/nixos.nix
    ../modules/nixos-desktop.nix
    ../modules/fonts.nix
    ../modules/vaultwarden.nix
    ../modules/home-assistant.nix
    ../modules/docker.nix
    ../modules/hermes-container.nix
    ../hardware-configuration.nix
    inputs.sops-nix.nixosModules.sops
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs constants; };
  home-manager.users.${constants.username} = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/moguro.nix
      ../home/security.nix
      ../home/stylix.nix
    ];
  };

  home-manager.users."family" = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/moguro.nix
      ../home/stylix.nix
    ];
  };


  system.configurationRevision =
    self.rev or self.dirtyRev or null;
  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "moguro";
  system.stateVersion = "26.11";

  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  fileSystems."/mnt/Fresh" = {
    device = "/dev/disk/by-label/Fresh";
    fsType = "ntfs3";
    options = [
      "defaults"
      "x-systemd.automount"
      "rw"
      "uid=1001"
      "gid=100"
      "umask=0002"
      "nofail"
    ];
  };

  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "smbnix";
        security = "user";
        "map to guest" = "never";
      };

      public = {
        path = "/mnt/Fresh";
        browseable = "yes";
        "guest ok" = "no";
        "read only" = "no";
        "valid users" = "family";
        "force user" = "family";
        "force group" = "users";
        "create mask" = "0664";
        "directory mask" = "0775";
      };
    };
  };

  sops.secrets."samba-password" = {
    sopsFile = ../secrets/samba.yaml;
    restartUnits = [ "samba-set-password.service" ];
  };

  systemd.services.samba-set-password = {
    description = "Set Samba password for family user";
    after = [ "samba-smbd.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      password=$(< ${config.sops.secrets."samba-password".path})
      printf '%s\n%s\n' "$password" "$password" |
        ${config.services.samba.package}/bin/smbpasswd -s -a family
    '';
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  services.avahi = {
    enable = true;
    openFirewall = true;
    publish = {
      enable = true;
      userServices = true;
    };
  };
}
