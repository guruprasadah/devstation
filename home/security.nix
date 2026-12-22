{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ffmpeg
    nmap
    mitmproxy
    apktool
    apksigner
    yt-dlp
    zsteg
  ];
}
