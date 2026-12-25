{ lib, pkgs, ... }:

let
  sanskrit2003 = pkgs.stdenvNoCC.mkDerivation {
    pname = "sanskrit2003";
    version = "1.20";

    src = pkgs.fetchurl {
      url = "https://www.oah.in/Sanskrit/Sanskrit2003_30.07.2019.zip";
      hash = "sha256-89AKxcw4x5xwfhFoFIE4GH9Tue+Y7Vh7cPh4MTgbBSk=";
    };

    nativeBuildInputs = [ pkgs.unzip ];

    unpackPhase = ''
      runHook preUnpack
      unzip -q "$src"
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      install -Dm644 "Sanskrit2003 - 30.07.2019.otf" "$out/share/fonts/opentype/Sanskrit2003.otf"
      runHook postInstall
    '';

    meta = {
      description = "Sanskrit 2003 Devanagari OpenType font";
      homepage = "https://www.oah.in/Sanskrit/itranslator2003.htm";
      license = lib.licenses.free;
    };
  };

  vijaya = pkgs.stdenvNoCC.mkDerivation {
    pname = "vijaya";
    version = "6.81";

    src = pkgs.fetchurl {
      url = "https://static.wfonts.com/download/data/2016/07/12/vijaya/vijaya.zip";
      hash = "sha256-+m4ux2+6jtmne0Xk7CwngjC8+v7nxbSoW2Wl6mXIX1s=";
    };

    nativeBuildInputs = [ pkgs.unzip ];

    unpackPhase = ''
      runHook preUnpack
      unzip -q "$src" vijaya.ttf vijayab.ttf
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      install -Dm644 vijaya.ttf "$out/share/fonts/truetype/vijaya.ttf"
      install -Dm644 vijayab.ttf "$out/share/fonts/truetype/vijayab.ttf"
      runHook postInstall
    '';

    meta = {
      description = "Vijaya Tamil font family";
      homepage = "https://learn.microsoft.com/en-us/typography/font-list/vijaya";
      license = lib.licenses.unfree;
    };
  };
in
{
  fonts.packages = [
    sanskrit2003
    vijaya
  ];
}
