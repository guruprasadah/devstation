{ pkgs, ... }:
{
  programs.chromium = {
    enable = true;
    extensions = [
      "cjpalhdlnbpafiamejdnhcphjbkeiagm"
      "nngceckbapebfimnlniiiahkandclblb"
    ];
  };

  xdg.desktopEntries."chromium-loopback" = {
    name = "Chromium Loopback";
    genericName = "Web Browser";
    comment = "Chromium with system-wide echo cancellation disabled for Speaker to Mic";
    exec = "${pkgs.chromium}/bin/chromium --disable-features=ChromeWideEchoCancellation %U";
    icon = "chromium";
    categories = [
      "Network"
      "WebBrowser"
    ];
    settings.StartupWMClass = "chromium-browser";
  };

  home.packages = with pkgs; [
    zoom-us
    libreoffice
    obs-studio
    tenacity
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "chromium-browser.desktop";
      "x-scheme-handler/http" = "chromium-browser.desktop";
      "x-scheme-handler/https" = "chromium-browser.desktop";
      "x-scheme-handler/about" = "chromium-browser.desktop";
      "x-scheme-handler/unknown" = "chromium-browser.desktop";
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/shell" = {
        always-show-log-out = true;
      };
      "org/gnome/desktop/wm/preferences" = {
        button-layout = ":minimize,maximize,close";
      };
    };
  };
}
