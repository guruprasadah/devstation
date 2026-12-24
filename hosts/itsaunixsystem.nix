{ self, inputs, constants, ... }:
{
  imports = [
    ../modules/common.nix
    ../modules/nixpkgs.nix
    ../modules/darwin.nix
    inputs.nix-homebrew.darwinModules.nix-homebrew
  ];
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs constants; };
  home-manager.users.${constants.username} = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/stylix.nix
      ../home/security.nix
    ];
  };

  system.configurationRevision =
    self.rev or self.dirtyRev or null;
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.defaults.controlcenter.BatteryShowPercentage = true;
}
