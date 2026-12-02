#!/usr/bin/env bash
# Lecture seule : etat de la production apres deploiement.
main() {
  local moi="${SSH_CLIENT%% *}"
  echo "== services"
  for s in mediliv-api nginx postgresql fail2ban mediliv-backup.timer mediliv.service mediliv_backend.service; do
    echo "$s : $(systemctl is-active "$s")"
  done
  local debut; debut="$(systemctl show mediliv-api -p ActiveEnterTimestamp --value)"
  echo "API demarree : $debut"
  echo "== API : erreurs depuis le redemarrage (journal systemd et fichiers)"
  local depuis; depuis="$(date -u -d "$debut" +%Y-%m-%dT%H:%M)"
  { sudo journalctl -u mediliv-api --since "$debut" --no-pager -o cat; sudo sh -c 'cat /opt/mediliv/logs/*.log 2>/dev/null'; } \
    | awk -v d="$depuis" 'substr($1, 1, 16) >= d && $2 == "ERROR"' | sed 's/.* --- \[[^]]*\] //' | cut -c1-170 | sort | uniq -c | sort -rn | head -n 6
  echo "(fin des erreurs)"
  echo "== pharmacies de garde"
  { sudo journalctl -u mediliv-api --since "$debut" --no-pager -o cat; sudo sh -c 'cat /opt/mediliv/logs/*.log 2>/dev/null'; } \
    | awk -v d="$depuis" 'substr($1, 1, 16) >= d' | grep -a 'pharmacies de garde' | sed 's/.* : //' | cut -c1-160 | sort -u | tail -n 2
  echo "== mes requetes API des 25 dernieres minutes, par code"
  local limite; limite="$(date -u -d '-25 min' +%d/%b/%Y:%H:%M)"
  sudo awk -v moi="$moi" -v l="$limite" '$1 == moi && index($7, "/ws/") == 1 && substr($4, 2, 17) >= l { n[$9]++ } END { for (c in n) printf "HTTP %s : %d\n", c, n[c] }' /var/log/nginx/access.log | sort
  echo "== /ws/ligne-commande/lister sur la meme periode"
  sudo awk -v moi="$moi" -v l="$limite" '$1 == moi && index($7, "/ws/ligne-commande/lister") == 1 && substr($4, 2, 17) >= l { print substr($4, 14, 8), $9, "duree=" $NF }' /var/log/nginx/access.log | tail -n 6
  echo "== reponses 499 / 5xx sur la meme periode"
  sudo awk -v l="$limite" 'substr($4, 2, 17) >= l && ($9 == 499 || $9 >= 500) { print substr($4, 14, 8), $6, $7, $9 }' /var/log/nginx/access.log | cut -c1-120 | tail -n 8
  echo "(fin)"
  echo "== requetes API des autres visiteurs depuis le premier deploiement (16:20 UTC)"
  sudo awk -v moi="$moi" '$1 != moi && index($7, "/ws/") == 1 && substr($4, 2, 17) >= "27/Nov/2026:16:20" { n[$9]++ } END { for (c in n) printf "HTTP %s : %d\n", c, n[c] }' /var/log/nginx/access.log | sort
  echo "(fin)"
  echo "== fichiers preserves"
  sudo test -f /opt/mediliv/api/yengapay-local.properties && echo "yengapay-local.properties : present"
  echo "copies de WAR : $(sudo sh -c 'ls -1 /opt/mediliv/api/ | grep -c "abproject.war."')"
  echo "sauvegardes de base : $(sudo sh -c 'ls -1 /var/backups/mediliv | wc -l') fichier(s)"
  echo "== ecoute"
  sudo ss -ltnH | awk '{print $4}' | grep -E ':(22|80|443|8070|5432|8000)$' | sort -u | tr '\n' ' '; echo
  echo "== SSH"
  sudo sshd -T 2>/dev/null | grep -E '^(passwordauthentication|permitrootlogin) ' | tr '\n' ' '; echo
  echo "minuteur de retour arriere : $(systemctl is-active mediliv-ssh-rollback2.timer 2>/dev/null)"
  sudo fail2ban-client status sshd | grep -E 'Currently banned' | sed 's/^[^A-Z]*//'
}
main "$@" </dev/null
