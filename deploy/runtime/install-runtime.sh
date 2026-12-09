#!/usr/bin/env bash
set -euo pipefail
cd /opt/vetsm-entrega
sudo dnf install -y docker openssl
sudo systemctl enable --now docker
if ! sudo docker compose version >/dev/null 2>&1; then
  COMPOSE_TMP=$(mktemp -d)
  curl -fsSL https://github.com/docker/compose/releases/download/v5.6.0/docker-compose-linux-x86_64 -o "$COMPOSE_TMP/docker-compose-linux-x86_64"
  curl -fsSL https://github.com/docker/compose/releases/download/v5.6.0/docker-compose-linux-x86_64.sha256 -o "$COMPOSE_TMP/docker-compose-linux-x86_64.sha256"
  (cd "$COMPOSE_TMP" && sha256sum -c docker-compose-linux-x86_64.sha256)
  sudo install -D -m 0755 "$COMPOSE_TMP/docker-compose-linux-x86_64" /usr/local/lib/docker/cli-plugins/docker-compose
fi
sudo docker compose version
if ! swapon --noheadings --show | grep -q .; then
  if [ ! -e /swapfile-vetsm ]; then
    sudo fallocate -l 1G /swapfile-vetsm
    sudo chmod 600 /swapfile-vetsm
    sudo mkswap /swapfile-vetsm
  fi
  sudo swapon /swapfile-vetsm
  grep -q '^/swapfile-vetsm ' /etc/fstab || printf '/swapfile-vetsm none swap sw 0 0\n' | sudo tee -a /etc/fstab >/dev/null
fi
if [ ! -f .env ]; then
  umask 077
  cat > .env <<EOF
MYSQL_PASSWORD=$(openssl rand -hex 24)
MYSQL_ROOT_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 48)
APP_ADMIN_PASSWORD=Adm-$(openssl rand -hex 12)
EOF
fi
chmod 600 .env
chmod 644 artifacts/veterinaria.jar nginx.conf docker-compose.yml
find artifacts/frontend -type d -exec chmod 755 {} +
find artifacts/frontend -type f -exec chmod 644 {} +
sudo docker compose -p sanmarcos config --quiet
sudo docker compose -p sanmarcos up -d
READY=0
for ATTEMPT in $(seq 1 150); do
  if curl -fsS --max-time 3 http://127.0.0.1/api/health >/dev/null; then READY=1; break; fi
  sleep 2
done
sudo docker compose -p sanmarcos ps
if [ "$READY" != 1 ]; then
  sudo docker compose -p sanmarcos logs --tail=80 backend mysql
  exit 1
fi
curl -fsS http://127.0.0.1/api/health
printf '\nVETSM_DEPLOY_READY\n'
