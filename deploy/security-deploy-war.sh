#!/usr/bin/env bash
# Deploie le WAR corrige. Usage : bash -s -- <sha256 attendu>
# - garde une copie datee du WAR en service (jamais supprimee) ;
# - ne touche ni a yengapay-local.properties ni aux sauvegardes ;
# - revient a l'ancien WAR si l'API ne repond pas apres redemarrage.
main() {
  set -u
  local attendu="${1:-}"
  local nouveau=/tmp/mediliv-sec/abproject-new.war
  local cible=/opt/mediliv/api/abproject.war
  local props=/opt/mediliv/api/yengapay-local.properties
  local horodatage; horodatage="$(date +%Y%m%d-%H%M%S)"
  local copie="/opt/mediliv/api/abproject.war.avant-securite-${horodatage}"

  [ -f "$nouveau" ] || { echo "ECHEC : WAR transfere introuvable"; return 1; }
  local recu; recu="$(sha256sum "$nouveau" | cut -d' ' -f1)"
  if [ -z "$attendu" ] || [ "$recu" != "$attendu" ]; then
    echo "ECHEC : empreinte du WAR differente (transfert incomplet ?)"; return 1
  fi
  echo "WAR recu : empreinte conforme, $(stat -c %s "$nouveau") octets"

  sudo test -f "$props" && echo "yengapay-local.properties : present avant" || echo "ATTENTION : yengapay-local.properties absent avant"
  local empreinte_props; empreinte_props="$(sudo sha256sum "$props" 2>/dev/null | cut -d' ' -f1)"

  local proprio groupe
  proprio="$(sudo stat -c %U "$cible")"; groupe="$(sudo stat -c %G "$cible")"
  sudo cp -p "$cible" "$copie" || { echo "ECHEC : copie de l'ancien WAR impossible"; return 1; }
  echo "ancien WAR conserve : $copie"

  sudo install -o "$proprio" -g "$groupe" -m 644 "$nouveau" "$cible" || { echo "ECHEC : installation"; return 1; }
  sudo systemctl restart mediliv-api

  attendre() {
    local i code
    for i in $(seq 1 60); do
      code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://127.0.0.1:8070/ws/produit/lister)"
      if [ "$code" = "200" ]; then echo "API disponible apres environ $((i * 3)) s"; return 0; fi
      sleep 3
    done
    return 1
  }

  if attendre; then
    echo "DEPLOIEMENT : OK"
  else
    echo "ECHEC : l'API ne repond pas, retour a l'ancien WAR"
    sudo journalctl -u mediliv-api -n 25 --no-pager | cut -c1-220
    sudo install -o "$proprio" -g "$groupe" -m 644 "$copie" "$cible"
    sudo systemctl restart mediliv-api
    if attendre; then echo "RETOUR ARRIERE : OK (ancienne version en service)"; else echo "RETOUR ARRIERE : l'API ne repond toujours pas"; fi
    return 1
  fi

  local apres; apres="$(sudo sha256sum "$props" 2>/dev/null | cut -d' ' -f1)"
  if [ -n "$empreinte_props" ] && [ "$apres" = "$empreinte_props" ]; then
    echo "yengapay-local.properties : intact"
  else
    echo "ATTENTION : yengapay-local.properties a change ou manque"
  fi
  echo "service : $(systemctl is-active mediliv-api)"
  echo "ecoute : $(sudo ss -ltnp | grep -c '127.0.0.1:8070') socket(s) sur 127.0.0.1:8070, $(sudo ss -ltnp | grep ':8070' | grep -vc '127.0.0.1') ailleurs"
  echo "cle JWT : $(sudo grep -c 'aucune cl\|cle JWT\|clé JWT' /opt/mediliv/logs/*.log 2>/dev/null | awk -F: '{s+=$2} END {print s+0}') avertissement(s) dans les journaux"
  sudo journalctl -u mediliv-api --since '-3 min' --no-pager | grep -i 'jwt' | tail -n 3 | cut -c1-200
  rm -f "$nouveau"
  echo "copies de WAR conservees :"; sudo sh -c 'ls -1 /opt/mediliv/api/ | grep -c "abproject.war."'
}
main "$@" </dev/null
