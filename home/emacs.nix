{ pkgs, ... }:
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs-macport;

    extraPackages = epkgs: with epkgs; [
      evil
      treesit-grammars.with-all-grammars
    ];

    extraConfig = builtins.readFile ./init.el;
  };
}
