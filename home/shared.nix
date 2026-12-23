{ pkgs, ... }:

{
  imports = [
    ./nixvim.nix
    ./git.nix
    ./uv.nix
  ];

  home.packages = with pkgs; [
    ripgrep
    htop
    nodejs
    pnpm
    rustc
    rust-analyzer
    cargo
    fastfetch
    opencode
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
