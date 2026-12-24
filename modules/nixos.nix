{ lib, pkgs, constants, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    cloudflared
    sops
    ssh-to-age
  ];

  i18n.defaultLocale = "en_US.UTF-8";

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };

  networking.useDHCP = lib.mkDefault true;
  networking.firewall.enable = true;

  programs.zsh.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = true;
  };

  users.users.${constants.username} = {
    isNormalUser = true;
    home = "/home/${constants.username}";
    extraGroups = [ "wheel" ];
    shell = pkgs.zsh;
  };

  users.users."family" = {
    description = "Family";
    isNormalUser = true;
    home = "/home/family";
    extraGroups = [ "wheel" ];
  };

  security.sudo.wheelNeedsPassword = true;
}
