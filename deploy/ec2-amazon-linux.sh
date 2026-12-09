#!/usr/bin/env bash
# Amazon Linux 2023: React/Nginx, Spring Boot y MySQL en la misma instancia.
# Ejecutar como ec2-user. Conserva las credenciales y el volumen en ejecuciones posteriores.
set -euo pipefail

DEPLOY_ROOT=/opt/vetsm-entrega
COMPOSE_VERSION=v5.6.0
sudo install -d -o "$(id -u)" -g "$(id -g)" "$DEPLOY_ROOT"
sudo dnf install -y docker git openssl
sudo systemctl enable --now docker

if ! sudo docker compose version >/dev/null 2>&1; then
  COMPOSE_TMP=$(mktemp -d)
  curl -fsSL "https://github.com/docker/compose/releases/download/$COMPOSE_VERSION/docker-compose-linux-x86_64" -o "$COMPOSE_TMP/docker-compose-linux-x86_64"
  curl -fsSL "https://github.com/docker/compose/releases/download/$COMPOSE_VERSION/docker-compose-linux-x86_64.sha256" -o "$COMPOSE_TMP/docker-compose-linux-x86_64.sha256"
  (cd "$COMPOSE_TMP" && sha256sum -c docker-compose-linux-x86_64.sha256)
  sudo install -D -m 0755 "$COMPOSE_TMP/docker-compose-linux-x86_64" /usr/local/lib/docker/cli-plugins/docker-compose
fi
sudo docker compose version

if ! swapon --noheadings --show | grep -q .; then
  if [ ! -e /swapfile-vetsm ]; then
    sudo fallocate -l 2G /swapfile-vetsm
    sudo chmod 600 /swapfile-vetsm
    sudo mkswap /swapfile-vetsm
  fi
  sudo swapon /swapfile-vetsm
  grep -q '^/swapfile-vetsm ' /etc/fstab || printf '/swapfile-vetsm none swap sw 0 0\n' | sudo tee -a /etc/fstab >/dev/null
fi

mkdir -p "$DEPLOY_ROOT/repos"
for PROJECT in backend frontend; do
  if [ "$PROJECT" = backend ]; then
    REPO=https://github.com/Angellssj/backend-veterinaria.git
  else
    REPO=https://github.com/Roselin2831/VETERINARIA_SAN_MARCOS.git
  fi
  CHECKOUT="$DEPLOY_ROOT/repos/$PROJECT"
  if [ ! -d "$CHECKOUT/.git" ]; then
    git clone --branch main --single-branch "$REPO" "$CHECKOUT"
  else
    git -C "$CHECKOUT" pull --ff-only origin main
  fi
done

BACKEND="$DEPLOY_ROOT/repos/backend/backend"
ENV_FILE="$BACKEND/.env"
if [ ! -f "$ENV_FILE" ]; then
  umask 077
  cat > "$ENV_FILE" <<EOF
HTTP_PORT=80
SPRING_PORT=8080
SPRING_BIND=127.0.0.1
MYSQL_PASSWORD=$(openssl rand -hex 24)
MYSQL_ROOT_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 48)
APP_ADMIN_EMAIL=admin@sanmarcos.cl
APP_ADMIN_PASSWORD=Adm-$(openssl rand -hex 12)
APP_SEED_DEMO_CLIENT=false
CORS_ALLOWED_ORIGINS=
EOF
fi
chmod 600 "$ENV_FILE"

# El repositorio Java contiene una copia anterior del frontend: usar el repositorio React actual.
cat > "$DEPLOY_ROOT/compose.override.yml" <<EOF
services:
  mysql:
    mem_limit: 512m
    command: ["--innodb-buffer-pool-size=128M", "--max-connections=30", "--performance-schema=OFF"]
  backend:
    mem_limit: 512m
  frontend:
    mem_limit: 128m
    build:
      context: $DEPLOY_ROOT/repos/frontend
EOF

COMPOSE=(sudo docker compose --parallel 1 --project-name sanmarcos --project-directory "$BACKEND" --env-file "$ENV_FILE" -f "$BACKEND/docker-compose.aws.yml" -f "$DEPLOY_ROOT/compose.override.yml")
"${COMPOSE[@]}" config --quiet
"${COMPOSE[@]}" build backend
"${COMPOSE[@]}" build frontend
"${COMPOSE[@]}" up -d
READY=0
for ATTEMPT in $(seq 1 120); do
  if curl -fsS --max-time 3 http://127.0.0.1/api/health >/dev/null; then READY=1; break; fi
  sleep 2
done
if [ "$READY" != 1 ]; then
  "${COMPOSE[@]}" ps
  "${COMPOSE[@]}" logs --tail=60 backend mysql
  exit 1
fi
"${COMPOSE[@]}" ps
git -C "$DEPLOY_ROOT/repos/backend" log -1 --oneline
git -C "$DEPLOY_ROOT/repos/frontend" log -1 --oneline
printf '\nAPI y tienda disponibles en el puerto 80.\nCredenciales privadas: %s\n' "$ENV_FILE"
