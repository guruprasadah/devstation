{ pkgs, ... }:
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs-macport;

    extraPackages = epkgs: with epkgs; [
      evil
    ];

    extraConfig = builtins.readFile ./init.el;
  };
}
