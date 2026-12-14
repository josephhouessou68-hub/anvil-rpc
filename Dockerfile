FROM ghcr.io/foundry-rs/foundry:latest

USER root
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates caddy \
    && curl -fsSL https://github.com/tsl0922/ttyd/releases/latest/download/ttyd.x86_64 -o /usr/local/bin/ttyd \
    && chmod +x /usr/local/bin/ttyd \
    && rm -rf /var/lib/apt/lists/*

# Script de démarrage : Anvil (8545) + ttyd (7681) + Caddy (PORT Render)
RUN cat << 'EOF' > /start.sh
#!/bin/sh
set -e

anvil --host 127.0.0.1 --port 8545 &

# Identifiants lus depuis Render avec repli admin:admin
ttyd -p 7681 -i 127.0.0.1 -b /shell -c "${SHELL_USER:-admin}:${SHELL_PASS:-admin}" bash &

cat << CADDY > /etc/caddy/Caddyfile
:${PORT:-8545} {
    handle /shell* {
        reverse_proxy 127.0.0.1:7681
    }
    handle {
        reverse_proxy 127.0.0.1:8545
    }
}
CADDY

exec caddy run --config /etc/caddy/Caddyfile
EOF
RUN chmod +x /start.sh

ENTRYPOINT ["/start.sh"]

