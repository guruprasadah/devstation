{
  description = "System flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
    };
  };

  outputs = inputs@{ self, nix-darwin, home-manager, ... }:
  let
    constants = import ./constants.nix;
    specialArgs = {
      inherit self inputs constants;
    };
  in
  {
    darwinConfigurations."itsaunixsystem" = nix-darwin.lib.darwinSystem {
      modules = [
        ./hosts/itsaunixsystem.nix
        home-manager.darwinModules.home-manager
      ];
      inherit specialArgs;
    };
  };
}
