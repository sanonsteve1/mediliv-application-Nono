#!/usr/bin/env bash
# Publie des fichiers du site deja transferes dans /tmp/mediliv-sec/site.
# - n'efface rien dans /var/www/mediliv ;
# - garde une copie datee de l'index.html en service ;
# - installe index.html en dernier, pour que les fichiers qu'il reference existent deja.
main() {
  set -u
  local source=/tmp/mediliv-sec/site
  local site=/var/www/mediliv
  local copie="/home/ubuntu/site-backups/$(date +%Y%m%d-%H%M%S)"
  [ -f "$source/index.html" ] || { echo "ECHEC : index.html non transfere"; return 1; }

  mkdir -p "$copie" && cp -p "$site/index.html" "$copie/index.html"
  echo "ancien index.html conserve : $copie/index.html"

  local f nom
  for f in "$source"/*.js "$source"/*.css; do
    [ -f "$f" ] || continue
    nom="$(basename "$f")"
    sudo install -o ubuntu -g www-data -m 644 "$f" "$site/$nom"
    echo "installe : $nom ($(stat -c %s "$site/$nom") octets)"
  done
  # Chaque script reference par le nouvel index doit exister avant la bascule.
  local manquant=0
  for nom in $(grep -oE '(src|href)="[^"]+\.(js|css)"' "$source/index.html" | sed -E 's/.*="([^"]+)"/\1/'); do
    [ -f "$site/$nom" ] || { echo "MANQUANT : $nom"; manquant=1; }
  done
  if [ "$manquant" -ne 0 ]; then echo "ECHEC : index.html non remplace"; return 1; fi

  sudo install -o ubuntu -g www-data -m 644 "$source/index.html" "$site/index.html"
  echo "installe : index.html"
  rm -rf "$source"

  local url=https://mediliv.duckdns.org
  tester() { curl -s --max-time 10 --resolve mediliv.duckdns.org:443:127.0.0.1 "$@"; }
  local principal; principal="$(tester "$url/" | grep -oE 'main-[A-Z0-9]+\.js' | head -n 1)"
  echo "site -> $(tester -o /dev/null -w '%{http_code}' "$url/"), script principal : $principal"
  echo "script principal -> $(tester -o /dev/null -w '%{http_code}' "$url/$principal")"
  echo "fichiers en ligne contenant le nouveau numero : $(grep -l '74 65 99 99' "$site"/*.js | xargs -n1 basename | tr '\n' ' ')"
  echo "nombre de fichiers a la racine du site : $(find "$site" -maxdepth 1 -type f | wc -l)"
}
main "$@" </dev/null
