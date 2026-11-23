{ ... }:
{
  flake.modules.nixos.immich = {
    services.immich = {
      enable = true;

      # Comme Radicale : écoute sur toutes les interfaces
      host = "0.0.0.0";
      port = 2283;

      settings.logging = {
        enabled = true;
        level = "warn";
      };

      # Stockage par défaut : /var/lib/immich
      # mediaLocation = "/var/lib/immich";

      # PostgreSQL local géré automatiquement par le module
      database.enable = true;

      # Machine learning (reconnaissance faciale, recherche intelligente)
      machine-learning.enable = false;
    };

    services.redis.servers.immich.logLevel = "warning";
  };
}
