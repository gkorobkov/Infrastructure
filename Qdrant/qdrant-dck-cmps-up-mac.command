#!/bin/sh
# Start Qdrant from Finder or Terminal; keep .env and data on later runs.
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
export PATH="/Applications/Docker.app/Contents/Resources/bin:$HOME/Applications/Docker.app/Contents/Resources/bin:$HOME/.docker/bin:$PATH"
echo "Goal: Check Docker Engine"
docker info >/dev/null || { echo "Start Docker Desktop and run this file again."; exit 1; }
if [ ! -e .env ]; then
  echo "Goal: Create .env from .env.example"
  cp -n .env.example .env
fi
echo "Goal: Check/create app-network"
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
echo "Goal: Start Qdrant"
docker compose --env-file .env -f docker-compose.yml up -d
docker compose --env-file .env -f docker-compose.yml ps
echo "Goal: Wait for Qdrant REST API"
i=0
until curl -fsS --max-time 3 http://127.0.0.1:6333/readyz >/dev/null 2>&1; do
  i=$((i+1)); [ "$i" -lt 60 ] || { echo "Qdrant not ready; inspect Docker Desktop logs."; exit 1; }
  sleep 2
done
echo "Qdrant is ready: http://localhost:6333/dashboard"
open http://localhost:6333/dashboard || true
