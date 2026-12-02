#!/bin/bash
# Durcissement du serveur Mediliv. Idempotent. N'affiche aucun secret.
# Les fichiers de configuration modifies sont d'abord copies dans
# /home/ubuntu/security-backups/<horodatage>/ (jamais supprimes).
#
# Fichiers attendus dans /tmp/mediliv-sec/ :
#   mediliv-locations.conf, mediliv-security-headers.conf, nginx-mediliv-security.conf
set -uo pipefail

SRC=/tmp/mediliv-sec
STAMP="$(date -u +%Y%m%d-%H%M%S)"
BK="/home/ubuntu/security-backups/$STAMP"
UNIT=/etc/systemd/system/mediliv-api.service
ENVF=/etc/mediliv/api.env
PGCONF=/etc/postgresql/17/main/postgresql.conf
PGHBA=/etc/postgresql/17/main/pg_hba.conf
BACKUP_ENV=/opt/mediliv/backup/backup.env

ok()   { echo "  [OK] $*"; }
warn() { echo "  [!!] $*"; }
step() { echo; echo "== $* =="; }

api_up() {
  # Attend que l'API reponde en local (jusqu'a $1 secondes).
  local i
  for i in $(seq 1 "$1"); do
    if [ "$(curl -s -o /dev/null -m 5 -w '%{http_code}' http://127.0.0.1:8070/ws/produit/lister)" = "200" ]; then
      return 0
    fi
    sleep 2
  done
  return 1
}

# Tout le script est dans main() : bash le lit en entier avant d'executer,
# meme quand il arrive par l'entree standard (ssh ... | bash -s).
main() {
for f in mediliv-locations.conf mediliv-security-headers.conf nginx-mediliv-security.conf; do
  [ -f "$SRC/$f" ] || { echo "Fichier manquant : $SRC/$f"; exit 1; }
  sed -i 's/\r$//' "$SRC/$f"
done

step "0. Sauvegarde des configurations"
sudo mkdir -p "$BK"
sudo cp -a "$UNIT" "$PGCONF" "$PGHBA" /etc/nginx/nginx.conf \
  /etc/nginx/snippets/mediliv-locations.conf /etc/nginx/sites-available/mediliv "$BK/"
[ -f "$BACKUP_ENV" ] && sudo cp -a "$BACKUP_ENV" "$BK/backup.env"
[ -f "$ENVF" ] && sudo cp -a "$ENVF" "$BK/api.env"
sudo chown -R root:root "$BK"
sudo chmod -R go-rwx "$BK"
sudo chmod 711 /home/ubuntu/security-backups
ok "copie dans $BK (lecture root uniquement)"

step "1. Secrets de l'API : cle JWT, mot de passe base, ecoute locale"
sudo install -d -m 700 -o root -g root /etc/mediliv
OLD_DB_PW="$(sudo grep -oP '^Environment=SPRING_DATASOURCE_PASSWORD=\K.*' "$UNIT" || true)"
ROTATE_DB=0
if sudo test -f "$ENVF"; then
  ok "fichier d'environnement deja present : secrets conserves"
else
  JWT_KEY="$(openssl rand -hex 48)"
  if [ -z "$OLD_DB_PW" ] || [ "$OLD_DB_PW" = "mediliv" ]; then
    NEW_DB_PW="$(openssl rand -hex 24)"
    ROTATE_DB=1
  else
    NEW_DB_PW="$OLD_DB_PW"
  fi
  printf 'SPRING_DATASOURCE_PASSWORD=%s\nAPPLICATION_SECURITY_JWT_SECRET_KEY=%s\nSERVER_ADDRESS=127.0.0.1\n' \
    "$NEW_DB_PW" "$JWT_KEY" | sudo tee "$ENVF" >/dev/null
  sudo chown root:root "$ENVF"
  sudo chmod 600 "$ENVF"
  unset JWT_KEY
  ok "nouvelle cle JWT aleatoire (384 bits) ecrite dans $ENVF (600 root)"
fi

if [ "$ROTATE_DB" = "1" ]; then
  printf "ALTER ROLE mediliv PASSWORD '%s';\n" "$NEW_DB_PW" | sudo -u postgres psql -q -v ON_ERROR_STOP=1 >/dev/null \
    && ok "mot de passe PostgreSQL du role mediliv remplace (l'ancien etait la valeur par defaut)" \
    || { warn "echec du changement de mot de passe PostgreSQL"; exit 1; }
  if sudo test -f "$BACKUP_ENV" && sudo grep -q '^PGPASSWORD=' "$BACKUP_ENV"; then
    if sudo grep -qE '^PGUSER=mediliv\s*$' "$BACKUP_ENV"; then
      sudo sed -i -E "s|^PGPASSWORD=.*|PGPASSWORD=${NEW_DB_PW}|" "$BACKUP_ENV"
      sudo chmod 600 "$BACKUP_ENV"
      ok "mot de passe mis a jour pour la sauvegarde nocturne"
    else
      warn "backup.env n'utilise pas le role mediliv : non modifie"
    fi
  else
    warn "backup.env sans PGPASSWORD : verifier la sauvegarde"
  fi
fi

# Unite systemd : plus de secret en clair, fichier d'environnement, bac a sable leger.
if ! sudo grep -q "^EnvironmentFile=$ENVF" "$UNIT"; then
  sudo sed -i -E '/^Environment=SPRING_DATASOURCE_PASSWORD=/d' "$UNIT"
  sudo sed -i -E "s|^(Environment=JAVA_HOME=.*)$|\1\nEnvironmentFile=$ENVF\nNoNewPrivileges=true\nPrivateTmp=true\nProtectSystem=full|" "$UNIT"
  ok "unite mediliv-api : secrets sortis du fichier, EnvironmentFile + NoNewPrivileges/PrivateTmp/ProtectSystem"
else
  ok "unite mediliv-api deja durcie"
fi
sudo chmod 644 "$UNIT"
sudo systemctl daemon-reload

step "2. PostgreSQL : ecoute locale uniquement"
PG_CHANGED=0
if sudo grep -qE "^\s*listen_addresses\s*=\s*'\*'" "$PGCONF"; then
  sudo sed -i -E "s|^\s*listen_addresses\s*=.*|listen_addresses = 'localhost'\t\t# durci : ecoute locale uniquement|" "$PGCONF"
  PG_CHANGED=1
  ok "listen_addresses = 'localhost'"
else
  ok "listen_addresses deja restreint"
fi
if sudo grep -qE '^\s*host\s+all\s+all\s+0\.0\.0\.0/0' "$PGHBA"; then
  sudo sed -i -E 's|^(\s*host\s+all\s+all\s+0\.0\.0\.0/0.*)$|# durci (acces distant retire) : \1|' "$PGHBA"
  PG_CHANGED=1
  ok "regle pg_hba 0.0.0.0/0 retiree"
else
  ok "aucune regle pg_hba ouverte"
fi

step "3. Redemarrage PostgreSQL + API et verification"
if [ "$PG_CHANGED" = "1" ]; then
  sudo systemctl restart postgresql
  sleep 3
fi
sudo systemctl restart mediliv-api
if api_up 90; then
  ok "API de nouveau en ligne"
else
  warn "l'API ne repond pas : retour arriere automatique"
  sudo cp -a "$BK/mediliv-api.service" "$UNIT"
  sudo cp -a "$BK/postgresql.conf" "$PGCONF"
  sudo cp -a "$BK/pg_hba.conf" "$PGHBA"
  if [ "$ROTATE_DB" = "1" ]; then
    printf "ALTER ROLE mediliv PASSWORD '%s';\n" "$OLD_DB_PW" | sudo -u postgres psql -q >/dev/null
    [ -f "$BK/backup.env" ] && sudo cp -a "$BK/backup.env" "$BACKUP_ENV"
  fi
  sudo mv "$ENVF" "$BK/api.env.echec"
  sudo systemctl daemon-reload
  sudo systemctl restart postgresql
  sudo systemctl restart mediliv-api
  api_up 90 && warn "retour arriere effectue, API en ligne avec l'ancienne configuration" \
            || warn "API toujours indisponible apres retour arriere : voir /opt/mediliv/logs/api.err.log"
  sudo tail -n 25 /opt/mediliv/logs/api.err.log | sed -E 's/(password|secret|key)=[^ ,]+/\1=***/Ig'
  exit 1
fi
unset OLD_DB_PW NEW_DB_PW
echo "  ecoutes :"
sudo ss -tlnH | awk '{print "    " $4}' | sort -u

step "4. nginx : en-tetes de securite, version masquee, limite de debit sur la connexion"
sudo install -m 644 -o root -g root "$SRC/nginx-mediliv-security.conf" /etc/nginx/conf.d/mediliv-security.conf
sudo install -m 644 -o root -g root "$SRC/mediliv-security-headers.conf" /etc/nginx/snippets/mediliv-security-headers.conf
sudo install -m 644 -o root -g root "$SRC/mediliv-locations.conf" /etc/nginx/snippets/mediliv-locations.conf
sudo sed -i -E 's|^(\s*)server_tokens\s+[a-z]+;.*$|\1server_tokens off;|' /etc/nginx/nginx.conf
if sudo nginx -t 2>/dev/null; then
  sudo systemctl reload nginx
  ok "nginx recharge"
else
  warn "configuration nginx refusee : retour arriere"
  sudo nginx -t 2>&1 | tail -n 5
  sudo cp -a "$BK/nginx.conf" /etc/nginx/nginx.conf
  sudo cp -a "$BK/mediliv-locations.conf" /etc/nginx/snippets/mediliv-locations.conf
  sudo mv /etc/nginx/conf.d/mediliv-security.conf "$BK/mediliv-security.conf.refuse"
  sudo mv /etc/nginx/snippets/mediliv-security-headers.conf "$BK/mediliv-security-headers.conf.refuse"
  sudo nginx -t 2>/dev/null && sudo systemctl reload nginx
fi

step "5. Droits sur les fichiers"
sudo chown -R ubuntu:www-data /var/www/mediliv
sudo find /var/www/mediliv -type d -exec chmod 755 {} +
sudo find /var/www/mediliv -type f -exec chmod 644 {} +
ok "/var/www/mediliv : plus aucun fichier modifiable par tous"
sudo chmod 750 /opt/mediliv/logs
sudo chgrp ubuntu /opt/mediliv/logs/api.log /opt/mediliv/logs/api.err.log 2>/dev/null
sudo chmod 640 /opt/mediliv/logs/*.log 2>/dev/null
ok "journaux de l'API : lecture reservee a root et ubuntu"
sudo chmod 644 /opt/mediliv/api/*.war* 2>/dev/null
sudo chmod 600 /opt/mediliv/api/yengapay-local.properties 2>/dev/null
[ -f /home/ubuntu/applications/backend/.env ] && sudo chmod 600 /home/ubuntu/applications/backend/.env \
  && ok "ancienne appli Django : .env en 600"
[ -f "$BACKUP_ENV" ] && sudo chmod 600 "$BACKUP_ENV"

step "6. fail2ban (bannissement des attaques SSH)"
if ! dpkg -s fail2ban >/dev/null 2>&1; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q fail2ban >/dev/null 2>&1 \
    && ok "fail2ban installe" || warn "installation de fail2ban en echec"
fi
if dpkg -s fail2ban >/dev/null 2>&1; then
  sudo tee /etc/fail2ban/jail.d/mediliv.local >/dev/null <<'JAIL'
[DEFAULT]
ignoreip = 127.0.0.1/8 ::1
bantime = 1h
findtime = 10m
maxretry = 5
bantime.increment = true
bantime.maxtime = 1w
[sshd]
enabled = true
mode = aggressive
JAIL
  sudo systemctl enable fail2ban >/dev/null 2>&1
  sudo systemctl restart fail2ban
  sleep 4
  if systemctl is-active --quiet fail2ban; then
    ok "fail2ban actif"
    sudo fail2ban-client status sshd 2>/dev/null | grep -E 'Currently (failed|banned)|Total' | sed 's/^/    /'
  else
    warn "fail2ban ne demarre pas"
    sudo journalctl -u fail2ban -n 8 --no-pager | sed 's/^/    /'
  fi
fi

step "7. SSH (sans toucher a l'authentification par mot de passe)"
DROPIN=/etc/ssh/sshd_config.d/10-mediliv-hardening.conf
if [ ! -f "$DROPIN" ]; then
  sudo tee "$DROPIN" >/dev/null <<'SSHD'
# Durcissement Mediliv. PasswordAuthentication volontairement non modifie ici.
X11Forwarding no
MaxAuthTries 4
LoginGraceTime 30
PermitRootLogin no
SSHD
  sudo chmod 644 "$DROPIN"
  if sudo sshd -t 2>/dev/null; then
    # Filet de securite : si personne n'annule ce minuteur (apres avoir verifie
    # qu'une nouvelle connexion fonctionne), la modification est retiree.
    sudo systemd-run --quiet --on-active=600 --unit=mediliv-ssh-rollback \
      /bin/sh -c "rm -f $DROPIN; systemctl reload ssh" \
      && ok "retour arriere SSH automatique arme (10 min)"
    sudo systemctl reload ssh 2>/dev/null || sudo systemctl restart ssh.socket 2>/dev/null || true
    ok "SSH : X11Forwarding no, MaxAuthTries 4, LoginGraceTime 30, PermitRootLogin no"
  else
    warn "configuration SSH refusee : retiree"
    sudo rm -f "$DROPIN"
  fi
else
  ok "durcissement SSH deja en place"
fi

step "FIN"
echo "Sauvegarde des configurations : $BK"
}

main "$@" </dev/null
