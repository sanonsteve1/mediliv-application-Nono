#!/bin/bash
# Sauvegarde quotidienne de la base Mediliv.
# Le mot de passe est lu dans /opt/mediliv/backup/backup.env (non versionné).
set -euo pipefail

ENV_FILE=/opt/mediliv/backup/backup.env
DEST=/var/backups/mediliv
LOG=/opt/mediliv/logs/backup.log

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Fichier absent : $ENV_FILE" >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

mkdir -p "$DEST" "$(dirname "$LOG")"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
FILE="$DEST/mediliv-${STAMP}.dump"

pg_dump \
  --format=custom \
  --no-owner \
  --no-acl \
  --file="$FILE"

pg_restore --list "$FILE" >/dev/null
chmod 600 "$FILE"

ARCHIVE="${FILE}.gz"
gzip -c "$FILE" > "$ARCHIVE"
chmod 600 "$ARCHIVE"

BYTES="$(stat -c%s "$ARCHIVE")"
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) OK ${ARCHIVE} ${BYTES}" >> "$LOG"
echo "OK ${ARCHIVE} ${BYTES}"
