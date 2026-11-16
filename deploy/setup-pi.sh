#!/usr/bin/env bash
# Richtet auf dem Raspberry Pi Portainer und den Vasen-Generator ein.
# Aufruf vom Mac:   ssh pi 'sudo bash -s' < setup-pi.sh
# Mehrfach ausführbar: Vorhandenes bleibt erhalten, Fehlendes wird ergänzt.
set -euo pipefail

APP_DIR=/opt/vasen-generator
APP_PORT="${APP_PORT:-8080}"
REPO="git@github.com:aztinarGnailuJ/vasen-generator.git"
BRANCH=main
INTERVAL=60   # Sekunden zwischen zwei Prüfungen auf neue Commits

echo "== 1/4 Docker"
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

echo "== 2/4 Portainer"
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

echo "== 3/4 Deploy-Key für das private Repo"
mkdir -p "$APP_DIR/key"
if [ ! -f "$APP_DIR/key/id_ed25519" ]; then
  ssh-keygen -q -t ed25519 -N "" -C "vasen-generator@$(hostname)" -f "$APP_DIR/key/id_ed25519"
fi
chmod 600 "$APP_DIR/key/id_ed25519"

echo "== 4/4 App-Stack (nginx + Auto-Update)"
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
volumes:
  site:
  repo:
EOF
cd "$APP_DIR" && docker compose up -d

IP=$(hostname -I | awk '{print $1}')
echo
echo "================================================================"
echo " Portainer:        https://${IP}:9443   (innerhalb von 5 Min. Admin anlegen!)"
echo " Vasen-Generator:  http://${IP}:${APP_PORT}"
echo
echo " Diesen Deploy-Key im GitHub-Repo hinterlegen (nur lesen):"
cat "$APP_DIR/key/id_ed25519.pub"
echo "================================================================"
