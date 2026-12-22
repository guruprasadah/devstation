{ pkgs, inputs, constants, ... }:

{
  imports = [
    ../home/nixvim.nix
    ../home/git.nix
    ../home/uv.nix
    ../home/vscode.nix
    ../home/stylix.nix
    ../home/pandoc.nix
    ../home/ghostty.nix
    ../home/emacs.nix
  ];

  home.username = constants.username;
  home.homeDirectory =
    if pkgs.stdenv.isDarwin then "/Users/${constants.username}" else "/home/${constants.username}";

  home.packages = [ pkgs.ripgrep
                    pkgs.htop
                    pkgs.nodejs
                    pkgs.pnpm
                    pkgs.rustc
                    pkgs.rust-analyzer
                    pkgs.cargo
                    pkgs.fastfetch
                    pkgs.ffmpeg
                    pkgs.nmap
                    pkgs.mitmproxy
                    pkgs.apktool
                    pkgs.apksigner
                    pkgs.yt-dlp
                    pkgs.zsteg
                  ];
  home.sessionVariables = {
    PNPM_HOME = "$HOME/.local/share/pnpm";
  };
  home.sessionPath = [
    "$HOME/.local/share/pnpm"
  ];

  home.stateVersion = "26.05";

  programs.zsh.enable = true;
  home.shellAliases = {
    un = "uv run nvim .";
  };
}

