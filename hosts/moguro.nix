{ self, inputs, constants, ... }:
{
  imports = [
    ../modules/common.nix
    ../modules/nixpkgs.nix
    ../modules/nixos.nix
    ../modules/nixos-desktop.nix
    ../modules/vaultwarden.nix
    ../modules/home-assistant.nix
    ../modules/hermes-agent.nix
    ../hardware-configuration.nix
    inputs.sops-nix.nixosModules.sops
    inputs.hermes-agent.nixosModules.default
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit inputs constants; };
  home-manager.users.${constants.username} = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/moguro.nix
      ../home/security.nix
      ../home/stylix.nix
    ];
  };

  home-manager.users."family" = {
    imports = [
      ../home/shared.nix
      ../home/desktop.nix
      ../home/moguro.nix
      ../home/stylix.nix
    ];
  };


  system.configurationRevision =
    self.rev or self.dirtyRev or null;
  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "moguro";
  system.stateVersion = "26.11";

  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };
}
