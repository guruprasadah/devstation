{ ... }:
{
  programs.chromium = {
    enable = true;
    extensions = [
      "cjpalhdlnbpafiamejdnhcphjbkeiagm"
      "nngceckbapebfimnlniiiahkandclblb"
    ];
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/shell" = {
        always-show-log-out = true;
      };
    };
  };
}
