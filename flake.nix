{
  description = "System flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
    };
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, home-manager, ... }:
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

    nixosConfigurations."moguro" = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/moguro.nix
        home-manager.nixosModules.home-manager
      ];
      inherit specialArgs;
    };
  };
}
