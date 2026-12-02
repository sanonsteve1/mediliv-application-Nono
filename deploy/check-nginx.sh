#!/bin/bash
ls -la /etc/nginx/sites-enabled/
echo '===='
for f in /etc/nginx/sites-enabled/* /etc/nginx/sites-available/*; do
  echo "### $f"
  sudo cat "$f" 2>/dev/null || true
  echo
done
echo '==== conf.d ===='
ls -la /etc/nginx/conf.d/ 2>/dev/null || true
for f in /etc/nginx/conf.d/*; do
  [ -f "$f" ] || continue
  echo "### $f"
  sudo cat "$f"
  echo
done
