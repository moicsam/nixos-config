{ ... }:
{
  flake.modules.nixos.nix-gc = {
    nix.gc = {
      automatic = true;
      dates = "weekly";
      persistent = true;
      options = "--delete-older-than 14d";
    };

    nix.optimise = {
      automatic = true;
      dates = [ "Mon *-*-* 01:00:00" ];
    };
  };
}
