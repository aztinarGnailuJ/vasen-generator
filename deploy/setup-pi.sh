#!/usr/bin/env bash
# Richtet auf dem Raspberry Pi Portainer und den Vasen-Generator ein.
# Aufruf vom Mac:   ssh pi 'sudo bash -s' < setup-pi.sh
# Mehrfach ausführbar: Vorhandenes bleibt erhalten, Fehlendes wird ergänzt.
set -euo pipefail

APP_DIR=/opt/vasen-generator
APP_PORT="${APP_PORT:-8080}"
PROXY_PORT="${PROXY_PORT:-80}"
HOST="$(hostname)"
# Namen im lokalen Netz (mDNS/Bonjour). Beide werden veröffentlicht, falls ein Gerät nur einteilige .local-Namen kann.
APP_NAMES="vasengenerator.${HOST}.local vasengenerator.local"
PORTAINER_NAMES="portainer.${HOST}.local"
REPO="git@github.com:aztinarGnailuJ/vasen-generator.git"
BRANCH=main
INTERVAL=60   # Sekunden zwischen zwei Prüfungen auf neue Commits

echo "== 1/5 Docker"
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker >/dev/null 2>&1 || true
if [ -n "${SUDO_USER:-}" ] && ! id -nG "$SUDO_USER" | grep -qw docker; then
  usermod -aG docker "$SUDO_USER" && echo "   $SUDO_USER zur Gruppe docker hinzugefügt (wirkt nach neuem Login)"
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "   docker compose fehlt, wird installiert …"
  # 1. Versuch: Paket aus den Paketquellen (Docker-Repo bzw. Debian/Ubuntu)
  apt-get update -qq >/dev/null 2>&1 || true
  apt-get install -y -qq docker-compose-plugin >/dev/null 2>&1 \
    || apt-get install -y -qq docker-compose-v2 >/dev/null 2>&1 || true
  # 2. Versuch: offizielles Binary als CLI-Plugin von GitHub
  if ! docker compose version >/dev/null 2>&1; then
    case "$(uname -m)" in
      aarch64|arm64) ARCH=aarch64 ;;
      armv7l|armv7)  ARCH=armv7 ;;
      armv6l)        ARCH=armv6 ;;
      x86_64)        ARCH=x86_64 ;;
      *) echo "Unbekannte Architektur $(uname -m)"; exit 1 ;;
    esac
    mkdir -p /usr/local/lib/docker/cli-plugins
    curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-${ARCH}" \
      -o /usr/local/lib/docker/cli-plugins/docker-compose
    chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
  fi
  docker compose version >/dev/null 2>&1 || { echo "docker compose konnte nicht installiert werden"; exit 1; }
fi
echo "   $(docker compose version)"

echo "== 2/5 Portainer"
if ! docker ps -a --format '{{.Names}}' | grep -qx portainer; then
  docker volume create portainer_data >/dev/null
  docker run -d --name portainer --restart=always \
    -p 9443:9443 \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v portainer_data:/data \
    portainer/portainer-ce:lts >/dev/null
  echo "   Portainer gestartet"
else
  docker start portainer >/dev/null 2>&1 || true
  echo "   Portainer läuft bereits"
fi

echo "== 3/5 Deploy-Key für das private Repo"
mkdir -p "$APP_DIR/key"
if [ ! -f "$APP_DIR/key/id_ed25519" ]; then
  ssh-keygen -q -t ed25519 -N "" -C "vasen-generator@$(hostname)" -f "$APP_DIR/key/id_ed25519"
fi
chmod 600 "$APP_DIR/key/id_ed25519"

echo "== 4/5 App-Stack (nginx + Auto-Update + Proxy für Namen)"
if ss -ltnH "sport = :${PROXY_PORT}" 2>/dev/null | grep -q . && ! docker ps --format '{{.Names}}' | grep -q "vasen-generator-proxy"; then
  echo "   WARNUNG: Port ${PROXY_PORT} ist schon belegt. Mit PROXY_PORT=8088 neu starten oder den anderen Dienst stoppen."
fi
SITES=""; for n in $APP_NAMES; do SITES="${SITES:+$SITES, }http://$n"; done
PSITES=""; for n in $PORTAINER_NAMES; do PSITES="${PSITES:+$PSITES, }http://$n"; done
printf '%s {\n\treverse_proxy web:80\n}\n\n%s {\n\treverse_proxy portainer:9000\n}\n' "$SITES" "$PSITES" > "$APP_DIR/Caddyfile"
cat > "$APP_DIR/docker-compose.yml" <<EOF
name: vasen-generator
services:
  web:
    image: nginx:alpine
    restart: unless-stopped
    ports:
      - "${APP_PORT}:80"
    volumes:
      - site:/usr/share/nginx/html:ro
  updater:
    image: alpine:3.20
    restart: unless-stopped
    environment:
      REPO: "${REPO}"
      BRANCH: "${BRANCH}"
      INTERVAL: "${INTERVAL}"
    volumes:
      - site:/site
      - repo:/repo
      - ./key:/key:ro
    entrypoint: ["/bin/sh", "-c"]
    command:
      - |
        apk add --no-cache git openssh-client rsync >/dev/null
        mkdir -p /root/.ssh && cp /key/id_ed25519 /root/.ssh/id_ed25519 && chmod 600 /root/.ssh/id_ed25519
        ssh-keyscan -t ed25519 github.com > /root/.ssh/known_hosts 2>/dev/null
        while true; do
          if [ ! -d /repo/.git ]; then
            git clone -q --depth 1 -b "\$\$BRANCH" "\$\$REPO" /repo 2>/dev/null || echo "Klonen fehlgeschlagen (Deploy-Key schon im Repo hinterlegt?)"
          else
            git -C /repo fetch -q --depth 1 origin "\$\$BRANCH" && git -C /repo reset -q --hard FETCH_HEAD
          fi
          if [ -f /repo/index.html ]; then
            rsync -a --delete --exclude .git --exclude deploy /repo/ /site/
            echo "\$\$(date '+%F %T') online: \$\$(git -C /repo log -1 --format='%h %s')"
          fi
          sleep "\$\$INTERVAL"
        done
  proxy:
    image: caddy:2-alpine
    restart: unless-stopped
    ports:
      - "${PROXY_PORT}:80"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
volumes:
  site:
  repo:
EOF
cd "$APP_DIR" && docker compose up -d --remove-orphans
# Portainer ins Netz des Stacks hängen, damit der Proxy ihn unter seinem Namen erreicht
docker network connect vasen-generator_default portainer >/dev/null 2>&1 || true
docker compose restart proxy >/dev/null 2>&1 || true

echo "== 5/5 Namen im lokalen Netz (mDNS)"
command -v avahi-publish >/dev/null 2>&1 || apt-get install -y -qq avahi-utils avahi-daemon >/dev/null
systemctl enable --now avahi-daemon >/dev/null 2>&1 || true
cat > /usr/local/bin/mdns-alias <<'ALIAS'
#!/bin/sh
# Veröffentlicht einen zusätzlichen .local-Namen für die IP dieses Rechners
IP=$(hostname -I | awk '{print $1}')
exec /usr/bin/avahi-publish -a -R "$1" "$IP"
ALIAS
chmod +x /usr/local/bin/mdns-alias
cat > /etc/systemd/system/mdns-alias@.service <<'UNIT'
[Unit]
Description=mDNS-Alias %i
After=avahi-daemon.service network-online.target
Requires=avahi-daemon.service

[Service]
ExecStart=/usr/local/bin/mdns-alias %i
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
for n in $APP_NAMES $PORTAINER_NAMES; do systemctl enable --now "mdns-alias@${n}.service" >/dev/null 2>&1 && echo "   $n veröffentlicht"; done

IP=$(hostname -I | awk '{print $1}')
echo
echo "================================================================"
echo " Portainer:        http://portainer.${HOST}.local$( [ "$PROXY_PORT" != "80" ] && echo ":$PROXY_PORT" )"
echo "                   https://${IP}:9443   (innerhalb von 5 Min. Admin anlegen!)"
PORTSUFFIX=""; [ "$PROXY_PORT" != "80" ] && PORTSUFFIX=":$PROXY_PORT"
echo " Vasen-Generator:  http://vasengenerator.${HOST}.local${PORTSUFFIX}"
echo "                   http://vasengenerator.local${PORTSUFFIX}   (falls der lange Name nicht geht)"
echo "                   http://${IP}:${APP_PORT}   (direkt, ohne Namen)"
echo
echo " Diesen Deploy-Key im GitHub-Repo hinterlegen (nur lesen):"
cat "$APP_DIR/key/id_ed25519.pub"
echo "================================================================"
