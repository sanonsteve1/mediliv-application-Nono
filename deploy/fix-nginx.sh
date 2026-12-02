#!/bin/bash
set -euo pipefail

sudo tee /etc/nginx/sites-available/mediliv > /dev/null <<'NGINX'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name 135.125.243.169 vps-381a37e0.vps.ovh.net _;

    root /var/www/mediliv;
    index index.html;
    client_max_body_size 20M;

    # Spring Boot Mediliv admin API
    location /ws/ {
        proxy_pass http://127.0.0.1:8070/ws/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_read_timeout 120s;
    }

    # Django Mediliv mobile API (existant)
    location /api/ {
        proxy_pass http://127.0.0.1:8000/api/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /static/ {
        alias /home/ubuntu/mediliv_backend/BACK/Backend_Mediliv/mediliv_backend/staticfiles/;
        add_header Access-Control-Allow-Origin "*" always;
    }

    location /media/ {
        alias /home/ubuntu/mediliv_backend/BACK/Backend_Mediliv/mediliv_backend/media/;
        add_header Access-Control-Allow-Origin "*" always;
    }

    location /admin/ {
        proxy_pass http://127.0.0.1:8000/admin/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Angular admin SPA
    location / {
        try_files $uri $uri/ /index.html;
    }
}
NGINX

sudo rm -f /etc/nginx/sites-enabled/mediliv_backend
sudo ln -sfn /etc/nginx/sites-available/mediliv /etc/nginx/sites-enabled/mediliv
sudo nginx -t
sudo systemctl reload nginx
echo NGINX_FIXED
