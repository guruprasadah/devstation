{ pkgs, ... }:
{
  programs.chromium = {
    enable = true;
    extensions = [
      "cjpalhdlnbpafiamejdnhcphjbkeiagm"
      "nngceckbapebfimnlniiiahkandclblb"
    ];
  };

  home.packages = [
    pkgs.zoom-us
  ];

  dconf = {
    enable = true;
    settings = {
      "org/gnome/shell" = {
        always-show-log-out = true;
      };
    };
  };
}
