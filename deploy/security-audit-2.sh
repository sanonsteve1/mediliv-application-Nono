#!/bin/bash
# Complément d'audit (lecture seule, aucun secret affiché).

section() { printf '\n== %s\n' "$1"; }

section "MOTS DE PASSE SYSTEME (P = defini, L = verrouille, NP = vide)"
for u in root ubuntu postgres; do sudo passwd -S "$u" | awk '{print $1, $2}'; done

section "UNITE mediliv-api (secrets masques)"
systemctl cat mediliv-api | sed -E 's/(PASSWORD|SECRET|KEY|TOKEN)([A-Z_]*)=.*/\1\2=***/I'
echo "-- drop-ins"
ls -la /etc/systemd/system/mediliv-api.service.d 2>/dev/null || echo "aucun"

section "UNITE mediliv (Django)"
systemctl cat mediliv 2>/dev/null | sed -E 's/(PASSWORD|SECRET|KEY|TOKEN)([A-Z_]*)=.*/\1\2=***/I'

section "DJANGO : reglages sensibles"
SETTINGS=$(find /home/ubuntu/applications/backend -maxdepth 3 -name 'settings*.py' -not -path '*/venv/*' 2>/dev/null | head -3)
echo "$SETTINGS"
for s in $SETTINGS; do
  grep -nE '^\s*(DEBUG|ALLOWED_HOSTS|CORS_ALLOW_ALL_ORIGINS|CORS_ORIGIN_ALLOW_ALL|SESSION_COOKIE_SECURE|CSRF_COOKIE_SECURE)\b' "$s" | sed 's/^/  /'
  grep -cE "^\s*SECRET_KEY\s*=\s*['\"]" "$s" | sed 's/^/  SECRET_KEY en dur dans le fichier: /'
done
ls -la /home/ubuntu/applications/backend/.env 2>/dev/null
echo "-- la page de debug Django est-elle exposee ? (404 detaille)"
curl -s -o /tmp/dj404 -w '%{http_code}\n' http://127.0.0.1:8000/api/__introuvable__/
grep -c "You're seeing this error because you have" /tmp/dj404; rm -f /tmp/dj404

section "TRAFIC PAR ZONE (journal nginx courant + precedent)"
sudo sh -c 'cat /var/log/nginx/access.log /var/log/nginx/access.log.1 2>/dev/null' | awk '
  { split($7, a, "/"); z = "/" a[2] "/";
    if (z ~ /^\/(ws|api|admin|static|media|fichiers)\/$/) c[z]++; else c["autre"]++ }
  END { for (k in c) print c[k], k }' | sort -rn
echo "-- derniers appels /api/ et /admin/ (hors robots evidents)"
sudo sh -c 'cat /var/log/nginx/access.log.1 /var/log/nginx/access.log 2>/dev/null' | awk '$7 ~ /^\/(api|admin)\// {print $4, $6, $7, $9}' | tail -8

section "NGINX : configuration principale"
grep -nE '^\s*(user|worker_processes|server_tokens|include|limit_req_zone|ssl_)' /etc/nginx/nginx.conf
ls /etc/nginx/sites-enabled/ /etc/nginx/snippets/ /etc/nginx/conf.d/ 2>/dev/null

section "JOURNAUX DE L'API"
ls -la /opt/mediliv/logs/ 2>/dev/null | head -8
echo "-- mots de passe en clair dans les journaux ?"
sudo sh -c "grep -rlE 'motDePasse *= *[^,*\) ]' /opt/mediliv/logs 2>/dev/null | wc -l"
sudo journalctl -u mediliv-api --since '7 days ago' 2>/dev/null | grep -cE 'motDePasse *= *[^,*\) ]'

section "SAUVEGARDES"
ls -la /opt/mediliv/backup | head -12
systemctl cat mediliv-backup.service | grep -E 'User|ExecStart'

section "CRON ET TACHES"
sudo crontab -l 2>/dev/null | grep -vE '^\s*(#|$)'
crontab -l 2>/dev/null | grep -vE '^\s*(#|$)' | sed -E 's/(token|TOKEN)=[^& "]+/\1=***/g'
ls /etc/cron.d/

section "FICHIERS SUID INHABITUELS"
sudo find / -xdev -perm -4000 -type f 2>/dev/null | grep -vE '^/(usr/(bin|lib|libexec|sbin)|snap)/' | head

section "FICHIERS MODIFIABLES PAR TOUS (web et applis)"
sudo find /var/www /opt/mediliv /etc/nginx -xdev -perm -o+w -not -type l 2>/dev/null | head

section "DERNIERES CONNEXIONS REUSSIES"
last -n 8 -i 2>/dev/null | head -8
