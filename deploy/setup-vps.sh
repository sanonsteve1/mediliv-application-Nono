#!/bin/bash
set -euo pipefail

echo "=== 1. PostgreSQL mediliv ==="
sudo -u postgres psql -v ON_ERROR_STOP=1 <<'SQL'
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'mediliv') THEN
    CREATE ROLE mediliv LOGIN PASSWORD 'mediliv';
  ELSE
    ALTER ROLE mediliv WITH LOGIN PASSWORD 'mediliv';
  END IF;
END
$$;
SQL

sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname='mediliv'" | grep -q 1 \
  || sudo -u postgres createdb -O mediliv mediliv

sudo -u postgres psql -d mediliv -v ON_ERROR_STOP=1 <<'SQL'
CREATE EXTENSION IF NOT EXISTS postgis;
GRANT ALL ON SCHEMA public TO mediliv;
ALTER DATABASE mediliv OWNER TO mediliv;
SQL
echo "DB_OK"

echo "=== 2. App directories ==="
sudo mkdir -p /opt/mediliv/api /var/www/mediliv /opt/mediliv/fichiers /opt/mediliv/logs
sudo chown -R ubuntu:ubuntu /opt/mediliv /var/www/mediliv

echo "=== 3. systemd unit ==="
sudo tee /etc/systemd/system/mediliv-api.service > /dev/null <<'UNIT'
[Unit]
Description=Mediliv Spring Boot API
After=network.target postgresql.service
Requires=postgresql.service

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/opt/mediliv/api
Environment=JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
Environment=SPRING_DATASOURCE_PASSWORD=mediliv
ExecStart=/usr/bin/java -Xms256m -Xmx768m -jar /opt/mediliv/api/abproject.war
SuccessExitStatus=143
Restart=on-failure
RestartSec=10
StandardOutput=append:/opt/mediliv/logs/api.log
StandardError=append:/opt/mediliv/logs/api.err.log

[Install]
WantedBy=multi-user.target
UNIT

echo "=== 4. Nginx site ==="
sudo tee /etc/nginx/sites-available/mediliv > /dev/null <<'NGINX'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    root /var/www/mediliv;
    index index.html;

    client_max_body_size 20M;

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

    location / {
        try_files $uri $uri/ /index.html;
    }
}
NGINX

sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sfn /etc/nginx/sites-available/mediliv /etc/nginx/sites-enabled/mediliv
sudo nginx -t
sudo systemctl reload nginx

echo "=== 5. UFW ==="
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw --force enable
sudo ufw status

echo "SETUP_OK"
