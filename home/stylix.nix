{ inputs, ... }:

{
  imports = [
    inputs.stylix.homeModules.stylix
  ];

  stylix = {
    enable = true;

    overlays.enable = false;

    image = ./wallpapers/jesse_pinkman_sunset.jpg;
    polarity = "dark";
  };
}
