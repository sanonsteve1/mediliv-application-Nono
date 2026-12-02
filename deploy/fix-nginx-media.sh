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

    # Django Mediliv mobile API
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

    # Fonts / assets Angular (primeicons, fontawesome, roboto, leaflet)
    # MUST be before Django /media/ which otherwise shadows them
    location ^~ /media/primeicons {
        root /var/www/mediliv;
        try_files $uri =404;
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }
    location ^~ /media/fontawesome {
        root /var/www/mediliv;
        try_files $uri =404;
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }
    location ^~ /media/roboto {
        root /var/www/mediliv;
        try_files $uri =404;
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }
    location ^~ /media/layers {
        root /var/www/mediliv;
        try_files $uri =404;
        expires 1y;
        access_log off;
    }
    location ^~ /media/marker {
        root /var/www/mediliv;
        try_files $uri =404;
        expires 1y;
        access_log off;
    }

    # Django uploaded media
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

sudo nginx -t
sudo systemctl reload nginx
echo NGINX_MEDIA_FIXED
