{ pkgs, inputs, ... }:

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

  home.username = "guruprasadah";
  home.homeDirectory = "/Users/guruprasadah";

  home.packages = [ pkgs.ripgrep
                    pkgs.htop
                    pkgs.nodejs
                    pkgs.pnpm
                    pkgs.rustc
                    pkgs.cargo
                    pkgs.fastfetch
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

