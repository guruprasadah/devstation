{ pkgs, config, constants, ... }:

let
  wallpaper = ../home/wallpapers/jesse_pinkman_sunset.jpg;
in
{
  environment.systemPackages = [
    pkgs.zsh
    pkgs.vim
    pkgs.desktoppr
  ];

  environment.systemPath = [
    "$HOME/.local/bin"
  ];

  programs.zsh.enable = true;

  nix-homebrew = {
    enable = true;
    enableRosetta = false;
    user = constants.username;
  };

  homebrew = {
    enable = true;
    brews = [
      "cloudflared"
      "esptool"
      "nvc"
    ];
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "none";
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  users.users.${constants.username} = {
    home = "/Users/${constants.username}";
    shell = pkgs.zsh;
  };

  system.primaryUser = constants.username;

  system.stateVersion = 6;

  system.activationScripts.postActivation.text = ''
    echo "Setting macOS wallpaper from Stylix..."
    sudo -u ${constants.username} ${pkgs.desktoppr}/bin/desktoppr "${wallpaper}"
  '';

}
