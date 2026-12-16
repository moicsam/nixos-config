{ inputs, ... }:
let
  mkBase = hmModule: { lib, ... }: {
    imports = [
      hmModule
      inputs.agenix.nixosModules.default
    ];

    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    console.keyMap = lib.mkDefault "fr-bepo";

    users.users.sam = {
      isNormalUser = true;
      password = "admin";
      extraGroups = [ "wheel" "networkmanager" "libvirtd" "docker" ];
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      extraSpecialArgs = { inherit inputs; };
    };
  };
in
{
  flake.modules.nixos.base = mkBase inputs.home-manager.nixosModules.home-manager;
  flake.modules.nixos.base-stable = mkBase inputs.home-manager-stable.nixosModules.home-manager;
}
