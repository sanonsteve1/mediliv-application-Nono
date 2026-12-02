#!/bin/bash
# Lecture seule : etat avant durcissement. N'affiche aucun secret.
echo "== mot de passe base : valeur par defaut ? =="
PW=$(sudo grep -oP '^Environment=SPRING_DATASOURCE_PASSWORD=\K.*' /etc/systemd/system/mediliv-api.service)
if [ "$PW" = "mediliv" ]; then echo "DB_PASSWORD=DEFAUT(mediliv)"; else echo "DB_PASSWORD=personnalise longueur=${#PW}"; fi
unset PW
echo "== roles postgres et bases =="
sudo -u postgres psql -Atc "select rolname, rolsuper, rolcanlogin from pg_roles where rolname !~ '^pg_'"
sudo -u postgres psql -Atc "select datname, pg_get_userbyid(datdba) from pg_database where not datistemplate"
echo "== django : service et .env =="
systemctl cat mediliv.service 2>/dev/null | grep -E '^(User|WorkingDirectory|EnvironmentFile|ExecStart)='
for f in /home/ubuntu/applications/backend/.env /home/ubuntu/applications/backend/*/.env; do
  [ -f "$f" ] && stat -c '%U:%G %a %n' "$f" && grep -oE '^(DB_NAME|DB_USER|DB_HOST|DJANGO_DEBUG|DEBUG)=[^ ]*' "$f"
done
echo "== sauvegardes =="
sudo stat -c '%U:%G %a %n' /opt/mediliv /opt/mediliv/backup /opt/mediliv/logs /opt/mediliv/logs/* 2>/dev/null
sudo ls /opt/mediliv/backup | tail -3
sudo cat /usr/local/bin/backup-mediliv-db.sh 2>/dev/null | grep -nE 'pg_dump|PGPASSWORD|sudo|chmod|umask' | sed -E 's/(PGPASSWORD=)[^ ]+/\1***/'
systemctl list-timers --all 2>/dev/null | grep -i mediliv
echo "== fichiers televerses =="
stat -c '%U:%G %a %n' /home/ubuntu /home/ubuntu/apps/mediliv/fichiers 2>/dev/null
echo "== cles ssh autorisees =="
sudo wc -l /home/ubuntu/.ssh/authorized_keys /root/.ssh/authorized_keys 2>/dev/null
echo "== paquets =="
apt-cache policy fail2ban | sed -n 1,3p
echo "== FIN =="
