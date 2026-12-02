#!/usr/bin/env bash
# Deuxieme etape de durcissement :
#   A. retrait de l'ancienne application Django (arret + routes nginx), sans
#      rien supprimer : code, base mediliv_db et unites systemd restent en place ;
#   B. SSH par cle uniquement, avec retour arriere automatique si personne ne
#      confirme qu'une nouvelle connexion fonctionne.
# Attend /tmp/mediliv-sec/mediliv-locations.conf. N'affiche aucun secret.
main() {
  set -u
  local horodatage; horodatage="$(date +%Y%m%d-%H%M%S)"
  local sauvegarde="/home/ubuntu/security-backups/${horodatage}"
  local snippet=/etc/nginx/snippets/mediliv-locations.conf
  local nouveau=/tmp/mediliv-sec/mediliv-locations.conf
  local dropin=/etc/ssh/sshd_config.d/10-mediliv-hardening.conf

  sudo mkdir -p "$sauvegarde" && sudo chmod 700 "$sauvegarde"
  echo "sauvegarde des configurations : $sauvegarde"

  echo
  echo "== A. Ancienne application Django"
  [ -f "$nouveau" ] || { echo "ECHEC : configuration nginx non transferee"; return 1; }
  sudo cp -p "$snippet" "$sauvegarde/mediliv-locations.conf"
  tr -d '\r' < "$nouveau" > "$nouveau.lf"
  sudo install -o root -g root -m 644 "$nouveau.lf" "$snippet"
  rm -f "$nouveau.lf"
  if sudo nginx -t 2>/dev/null; then
    sudo systemctl reload nginx
    echo "nginx : routes Django retirees, configuration rechargee"
  else
    sudo nginx -t 2>&1 | tail -n 3
    sudo cp -p "$sauvegarde/mediliv-locations.conf" "$snippet"
    echo "ECHEC : configuration nginx refusee, ancienne version remise en place"
    return 1
  fi

  local unite
  for unite in mediliv.service mediliv_backend.service; do
    if ! systemctl cat "$unite" >/dev/null 2>&1; then continue; fi
    # On ne touche qu'aux unites qui lancent bien l'ancienne application.
    if systemctl cat "$unite" 2>/dev/null | grep -qiE 'daphne|gunicorn|manage\.py|mediliv_backend'; then
      systemctl cat "$unite" 2>/dev/null | sudo tee "$sauvegarde/$unite.txt" >/dev/null
      echo "$unite : $(systemctl cat "$unite" 2>/dev/null | grep -E '^ExecStart=' | cut -c1-120)"
      sudo systemctl disable --now "$unite" >/dev/null 2>&1
      sudo systemctl reset-failed "$unite" >/dev/null 2>&1 || true
      echo "$unite : $(systemctl is-active "$unite") / $(systemctl is-enabled "$unite" 2>/dev/null)"
    else
      echo "$unite : ne ressemble pas a l'ancienne application, non modifiee"
    fi
  done
  sleep 2
  echo "port 8000 : $(sudo ss -ltnH | grep -c ':8000 ') ecoute(s)"
  echo "code et fichiers Django conserves : $(sudo test -d /home/ubuntu/applications/backend && echo oui || echo non)"
  echo "base mediliv_db conservee : $(sudo -u postgres psql -Atc "select count(*) from pg_database where datname = 'mediliv_db'")"
  local site=https://mediliv.duckdns.org
  tester() { curl -s -o /dev/null -w "$2" --max-time 10 --resolve mediliv.duckdns.org:443:127.0.0.1 "$site$1"; }
  echo "/api/      -> $(tester /api/ '%{http_code}')"
  echo "/admin/    -> $(tester /admin/ '%{http_code} %{content_type}')"
  echo "site       -> $(tester / '%{http_code}')"
  echo "API /ws/   -> $(tester /ws/produit/lister '%{http_code}')"
  local fichier; fichier="$(find /var/www/mediliv/media -maxdepth 1 -type f | head -n 1)"
  if [ -n "$fichier" ]; then
    echo "media Angular -> $(tester "/media/$(basename "$fichier")" '%{http_code}')"
  fi
  echo "media inexistant -> $(tester /media/inexistant.png '%{http_code}')"

  echo
  echo "== B. SSH par cle uniquement"
  local cles; cles="$(grep -cE '^(ssh-|ecdsa-|sk-)' /home/ubuntu/.ssh/authorized_keys 2>/dev/null)"
  if [ "${cles:-0}" -lt 1 ]; then echo "ARRET : aucune cle autorisee pour ubuntu, mot de passe conserve"; return 1; fi
  if ! sudo journalctl -u ssh --since '-2 min' --no-pager | grep -q 'Accepted publickey for ubuntu'; then
    echo "ARRET : cette connexion n'utilise pas une cle, mot de passe conserve"; return 1
  fi
  echo "cles autorisees pour ubuntu : $cles ; connexion actuelle par cle : oui"
  sudo cp -p "$dropin" "$sauvegarde/10-mediliv-hardening.conf"
  if ! sudo grep -qE '^\s*PasswordAuthentication\s+no' "$dropin"; then
    sudo tee -a "$dropin" >/dev/null <<'SSHD'
# Connexion par cle uniquement (demande du proprietaire, 27/11/2026).
PasswordAuthentication no
KbdInteractiveAuthentication no
SSHD
  fi
  if ! sudo sshd -t 2>/dev/null; then
    sudo cp -p "$sauvegarde/10-mediliv-hardening.conf" "$dropin"
    echo "ECHEC : configuration SSH refusee, ancienne version remise en place"; return 1
  fi
  # Filet de securite : sans confirmation sous 10 minutes, l'ancienne
  # configuration est remise en place.
  sudo systemctl stop mediliv-ssh-rollback2.timer >/dev/null 2>&1 || true
  sudo systemctl reset-failed mediliv-ssh-rollback2.service >/dev/null 2>&1 || true
  sudo systemd-run --quiet --on-active=600 --unit=mediliv-ssh-rollback2 \
    /bin/sh -c "cp -p '$sauvegarde/10-mediliv-hardening.conf' '$dropin'; systemctl reload ssh || systemctl restart ssh" \
    && echo "retour arriere automatique arme (10 min)"
  sudo systemctl reload ssh 2>/dev/null || sudo systemctl restart ssh 2>/dev/null || true
  echo "configuration effective : $(sudo sshd -T 2>/dev/null | grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication) ' | tr '\n' ' ')"
  echo "A CONFIRMER : ouvrir une nouvelle connexion par cle, puis annuler le minuteur mediliv-ssh-rollback2.timer"
  rm -f "$nouveau"
}
main "$@" </dev/null
