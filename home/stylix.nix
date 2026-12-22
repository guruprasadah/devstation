{ inputs, constants, ... }:

{
  imports = [
    inputs.stylix.homeModules.stylix
  ];

  stylix = {
    enable = true;

    overlays.enable = false;

    image = constants.wallpaper;
    polarity = "dark";
  };
}
