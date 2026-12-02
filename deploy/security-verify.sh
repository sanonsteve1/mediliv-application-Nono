#!/bin/bash
# fail2ban : suivre aussi les echecs journalises par sshd-session (OpenSSH >= 9.8).
main() {
if ! grep -q '^journalmatch' /etc/fail2ban/jail.d/mediliv.local; then
  printf 'journalmatch = _SYSTEMD_UNIT=ssh.service\n' | sudo tee -a /etc/fail2ban/jail.d/mediliv.local >/dev/null
  sudo fail2ban-client reload >/dev/null && echo "jail rechargee"
  sleep 3
fi
sudo fail2ban-client status sshd | grep -E 'Journal|failed|banned' | sed -E 's/(Banned IP list:).*/\1 (masquee)/'
echo "== echecs SSH par tranche de 10 min (derniere heure) =="
sudo journalctl -u ssh --since '-60min' --no-pager -o short-iso 2>/dev/null \
  | grep -E 'Failed password|Invalid user|Connection closed by (invalid|authenticating) user|maximum authentication' \
  | cut -c1-15 | sort | uniq -c
echo "== FIN =="
}
main "$@" </dev/null
