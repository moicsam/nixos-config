{ ... }:
{
  flake.modules.nixos.auto-upgrade = { config, ... }: {
    system.autoUpgrade = {
      enable = true;
      flake = "github:Sam5429/nixos-config#${config.networking.hostName}";

      # Le backup Plakar tourne à 03:00 -> upgrade après à 04:00
      dates = "04:00";
      randomizedDelaySec = "30min";
      persistent = true;

      flags = [
        "--print-build-logs"
        "--no-write-lock-file"
      ];

      allowReboot = true;
      rebootWindow = {
        lower = "04:00";
        upper = "06:00";
      };
    };
  };
}
