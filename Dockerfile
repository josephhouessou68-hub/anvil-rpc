FROM ghcr.io/foundry-rs/foundry:latest

USER root
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates nginx \
    && curl -fsSL https://github.com/tsl0922/ttyd/releases/latest/download/ttyd.x86_64 -o /usr/local/bin/ttyd \
    && chmod +x /usr/local/bin/ttyd \
    && rm -rf /var/lib/apt/lists/*

RUN cat << 'EOF' > /start.sh
#!/bin/sh
set -e

PORT_VAL="${PORT:-8545}"

anvil --host 127.0.0.1 --port 8545 &
ttyd -p 7681 -i 127.0.0.1 -b /shell -c "${SHELL_USER:-admin}:${SHELL_PASS:-admin}" bash &

cat << NGINX > /etc/nginx/sites-enabled/default
server {
    listen ${PORT_VAL};

    location /shell/ {
        proxy_pass http://127.0.0.1:7681/shell/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
    }

    location = /shell {
        return 301 /shell/;
    }

    location / {
        proxy_pass http://127.0.0.1:8545;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
    }
}
NGINX

rm -f /etc/nginx/sites-enabled/default.conf 2>/dev/null || true
exec nginx -g "daemon off;"
EOF
RUN chmod +x /start.sh

ENTRYPOINT ["/start.sh"]

