{ self, inputs, constants, ... }:
{
  imports = [
    ../modules/nixpkgs.nix
    ../modules/nixos.nix
    ../modules/nixos-desktop.nix
    ../modules/vaultwarden.nix
    ../hardware-configuration.nix
    inputs.sops-nix.nixosModules.sops
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs constants; };
  home-manager.users.${constants.username} = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/chromium.nix
      ../home/security.nix
      ../home/stylix.nix
    ];
  };

  system.configurationRevision =
    self.rev or self.dirtyRev or null;
  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "moguro";
  system.stateVersion = "26.11";

  
}
