{ ... }:
{
  flake.modules.nixos.backup = { pkgs, config, ... }:
    let
      kloset = "/root/.plakar";
      plakar = "${pkgs.plakar}/bin/plakar";
      dumpDir = "/var/lib/plakar-backup/immich-db";

      # immichExcludes = pkgs.writeText "plakar-immich-excludes" ''
      #    # Dumps .sql.gz faits par Immich (déjà couverts par notre pg_dump)
      #    /var/lib/immich/backups/
      #    # Regénérables par Immich (jobs de miniatures / transcodage)
      #    /var/lib/immich/thumbs/
      #    /var/lib/immich/encoded-video/
      #  '';

      backupScript = pkgs.writeShellScript "plakar-backup" ''
        set -euo pipefail
        export PLAKAR_PASSPHRASE="$(cat "$CREDENTIALS_DIRECTORY/passphrase")"

        # Créer le kloset s'il n'existe pas encore
        if ! ${plakar} at ${kloset} info >/dev/null 2>&1; then
          ${plakar} at ${kloset} create
        fi

        # --- Radicale ---
        ${plakar} at ${kloset} backup -tag "daily-backup" /var/lib/radicale/collections

        # --- Immich : dump de la base (AVANT les fichiers) ---
        mkdir -p ${dumpDir}
        ${pkgs.util-linux}/bin/runuser -u postgres -- \
          ${config.services.postgresql.package}/bin/pg_dump \
            --clean --if-exists immich \
          > ${dumpDir}/immich.sql.tmp
        mv ${dumpDir}/immich.sql.tmp ${dumpDir}/immich.sql

        ${plakar} at ${kloset} backup -tag "daily-backup" ${dumpDir}

        # --- Immich : photos / vidéos ---
        ${plakar} at ${kloset} backup \
            -tag "daily-backup" \
            /var/lib/immich
            # -ignore-file $${immichExcludes} \

        # --- CryptPad ---
        # DynamicUser + StateDirectory place les données dans /var/lib/private/cryptpad
        # et Plakar ne suit pas les symlinks : on résout le chemin réel.
        cryptpadDir="$(${pkgs.coreutils}/bin/realpath /var/lib/cryptpad 2>/dev/null || true)"
        if [ -n "$cryptpadDir" ] && [ -d "$cryptpadDir" ]; then
          ${plakar} at ${kloset} backup -tag "daily-backup" "$cryptpadDir"
        fi

        # Supp les dossier trop vieux
        ${plakar} at ${kloset} rm -before 1y -tag daily-backup
        ${plakar} at ${kloset} maintenance
        '';
    in
    {
      age.secrets.backup_passphrase.file = ../../secrets/backup_passphrase.age;

      environment.systemPackages = [ pkgs.plakar ];

      systemd.services.plakar-backup = {
        description = "Backup quotidien via Plakar";
        after = [ "radicale.service" "postgresql.service" "cryptpad.service" ];        serviceConfig = {
          Type = "oneshot";
          # force systemd à définir $HOME=/root
          User = "root";
          Environment = [ "HOME=/root" ];
          LoadCredential = "passphrase:${config.age.secrets.backup_passphrase.path}";
          ExecStart = backupScript;
        };
      };

      systemd.timers.plakar-backup = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "*-*-* 03:00:00"; # tous les jours à 3h du matin
          Persistent = true;             # rattrape les runs manqués (machine éteinte)
        };
      };
    };
}
