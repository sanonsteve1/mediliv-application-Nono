#!/bin/bash
# Restaure une sauvegarde Mediliv par-dessus la base actuelle.
# Usage : MEDILIV_RESTORE_CONFIRM=oui ./restore-mediliv-db.sh /var/backups/mediliv/mediliv-XXXX.dump.gz
set -euo pipefail

if [[ "${MEDILIV_RESTORE_CONFIRM:-}" != "oui" ]]; then
  echo "Restauration annulée. Relancez avec MEDILIV_RESTORE_CONFIRM=oui." >&2
  exit 1
fi

ARCHIVE="${1:-}"
if [[ -z "$ARCHIVE" || ! -f "$ARCHIVE" ]]; then
  echo "Indiquez une archive .dump ou .dump.gz existante." >&2
  exit 1
fi

ENV_FILE=/opt/mediliv/backup/backup.env
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

if [[ "$ARCHIVE" == *.gz ]]; then
  DUMP="$(mktemp /tmp/mediliv-restore.XXXXXX.dump)"
  trap 'rm -f "$DUMP"' EXIT
  gzip -dc "$ARCHIVE" > "$DUMP"
else
  DUMP="$ARCHIVE"
fi

pg_restore --clean --if-exists --no-owner --no-acl --dbname="$PGDATABASE" "$DUMP"
echo "Restauration terminée depuis ${ARCHIVE}"
