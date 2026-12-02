#!/bin/bash
# Audit de sécurité du serveur Mediliv. Lecture seule : ne modifie rien et
# n'affiche aucun secret (uniquement des présences, permissions et empreintes).
#
# Usage (depuis le poste de travail) :
#   Get-Content -Raw deploy/security-audit.sh | ssh ubuntu@HOTE "tr -d '\r' | bash -s"

section() { printf '\n== %s\n' "$1"; }

section "SYSTEME"
lsb_release -ds 2>/dev/null
uname -r
nginx -v 2>&1
java -version 2>&1 | head -1
psql --version 2>/dev/null

section "PORTS EN ECOUTE (adresse -> processus)"
sudo ss -tlnpH | awk '{ split($6, p, "\""); print $4, "->", p[2] }' | sort -u

section "PARE-FEU"
sudo ufw status verbose 2>&1 | head -25
echo "-- iptables INPUT policy"
sudo iptables -S INPUT 2>/dev/null | head -5

section "SSH"
sudo sshd -T 2>/dev/null | grep -Ei '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|permitemptypasswords|x11forwarding|maxauthtries|allowusers|logingracetime) '
echo "-- cles autorisees (ubuntu / root)"
wc -l < ~/.ssh/authorized_keys 2>/dev/null
sudo sh -c 'wc -l < /root/.ssh/authorized_keys' 2>/dev/null
echo "-- echecs SSH sur 24 h"
sudo journalctl -u ssh --since "24 hours ago" 2>/dev/null | grep -ciE 'failed password|invalid user'

section "PROTECTIONS"
echo "fail2ban: $(systemctl is-active fail2ban 2>&1)"
echo "unattended-upgrades: $(systemctl is-enabled unattended-upgrades 2>&1)"
echo "mises a jour en attente: $(apt list --upgradable 2>/dev/null | grep -c upgradable)"
echo "dont securite: $(apt list --upgradable 2>/dev/null | grep -ci security)"
[ -f /var/run/reboot-required ] && echo "REDEMARRAGE REQUIS" || echo "pas de redemarrage requis"

section "COMPTES"
echo "-- comptes avec shell"
grep -E '/(bash|sh|zsh)$' /etc/passwd | cut -d: -f1,3,7
echo "-- sudo sans mot de passe"
sudo grep -rhE 'NOPASSWD' /etc/sudoers /etc/sudoers.d 2>/dev/null | sed 's/^/  /'

section "SERVICES ACTIFS"
systemctl list-units --type=service --state=running --no-legend | awk '{print $1}' | tr '\n' ' '
echo

section "POSTGRESQL"
sudo -u postgres psql -Atc "show listen_addresses" 2>/dev/null | sed 's/^/listen_addresses=/'
sudo -u postgres psql -Atc "select rolname, rolsuper, rolcreaterole, rolcreatedb from pg_roles where rolcanlogin" 2>/dev/null
echo "-- pg_hba (hors commentaires)"
sudo sh -c 'grep -vE "^\s*(#|$)" /etc/postgresql/*/main/pg_hba.conf' 2>/dev/null

section "FICHIERS SENSIBLES (permissions uniquement)"
for f in /opt/mediliv/api /opt/mediliv/api/*.properties /opt/mediliv/api/*.json \
         /opt/mediliv/backup /etc/systemd/system/mediliv-api.service \
         /etc/systemd/system/mediliv-api.service.d /etc/mediliv /etc/mediliv/* \
         /etc/letsencrypt/live /home/ubuntu/.ssh /home/ubuntu/.ssh/authorized_keys; do
  [ -e "$f" ] && sudo stat -c '%a %U:%G %n' "$f"
done
echo "-- le mot de passe de la base est-il dans l'unite systemd (lisible par tous) ?"
systemctl cat mediliv-api 2>/dev/null | grep -c 'PASSWORD='
echo "-- fichiers lisibles par tous sous /opt/mediliv contenant un secret probable"
sudo find /opt/mediliv -maxdepth 2 -type f -perm -o+r \
  \( -name '*.properties' -o -name '*.json' -o -name '*.env' -o -name '*.sql' -o -name '*.zip' -o -name '*.gz' \) 2>/dev/null

section "CLE JWT"
# Compare l'empreinte de la clé effective à celle de la clé par défaut du
# dépôt (clé d'exemple publique). Aucune valeur n'est affichée.
DEFAUT_SHA=$(printf '%s' '404E635266556A586E3272357538782F413F4428472B4B6250645367566B5970' | sha256sum | cut -c1-16)
SURCHARGE=$(sudo sh -c "grep -rhs 'application.security.jwt.secret-key' /opt/mediliv/api/*.properties /etc/mediliv/* 2>/dev/null; systemctl cat mediliv-api 2>/dev/null | grep -i 'JWT_SECRET'" | tail -1 | sed -E 's/^[^=]*=//; s/^[^=]*JWT_SECRET[_A-Z]*=//' | tr -d '"')
if [ -z "$SURCHARGE" ]; then
  echo "aucune surcharge : la production utilise la cle par defaut du depot"
else
  S=$(printf '%s' "$SURCHARGE" | sha256sum | cut -c1-16)
  [ "$S" = "$DEFAUT_SHA" ] && echo "surcharge identique a la cle par defaut" || echo "cle propre a la production (longueur ${#SURCHARGE})"
fi

section "PROCESSUS APPLICATIFS (utilisateur)"
ps -eo user:12,comm:18,args | grep -E 'java|gunicorn|uvicorn|python|node' | grep -v grep | cut -c1-150

section "DJANGO (ancienne API /api/)"
ls -d /home/ubuntu/mediliv_backend 2>/dev/null
sudo ss -tlnpH | grep -c ':8000 '

section "NGINX"
sudo nginx -T 2>/dev/null | grep -E '^\s*(server_tokens|ssl_protocols|add_header|client_max_body_size|limit_req|limit_conn)' | sort | uniq -c

section "JOURNAUX API : tentatives suspectes sur 24 h"
sudo awk -v d="$(date -d '24 hours ago' '+%d/%b/%Y:%H')" '$0 ~ /\.env|\.git\/|wp-login|phpmyadmin|actuator|\/etc\/passwd|\.\.\//' /var/log/nginx/access.log 2>/dev/null | wc -l
echo "-- IP les plus actives"
sudo awk '{print $1}' /var/log/nginx/access.log 2>/dev/null | sort | uniq -c | sort -rn | head -5
