{ pkgs, ... }:
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacsMacport;

    extraPackages = epkgs: with epkgs; [
      evil
    ];

    extraConfig = builtins.readFile ./init.el;
  };
}
