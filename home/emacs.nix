{ pkgs, ... }:
{
  programs.emacs = {
    enable = true;
    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.emacs-macport else pkgs.emacs;

    extraPackages = epkgs: with epkgs; [
      evil
      treesit-grammars.with-all-grammars
    ];

    extraConfig = builtins.readFile ./init.el;
  };
}
