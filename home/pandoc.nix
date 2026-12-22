{ inputs, pkgs, ... }:
{
  programs.pandoc = {
    enable = true;

    defaults = {
      pdf-engine = "xelatex";
    };
  };
  home.packages = with pkgs; [
    (texliveMedium.withPackages (ps: [ ps.xetex ]))
  ];
}
