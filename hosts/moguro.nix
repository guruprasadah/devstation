{ self, inputs, constants, ... }:
{
  imports = [
    ../modules/nixpkgs.nix
    ../modules/nixos.nix
    ../modules/nixos-desktop.nix
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs constants; };
  home-manager.users.${constants.username} = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/security.nix
    ];
  };

  system.configurationRevision =
    self.rev or self.dirtyRev or null;
  nixpkgs.hostPlatform = "x86_64-linux";

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  networking.hostName = "moguro";
  system.stateVersion = "26.11";
}
