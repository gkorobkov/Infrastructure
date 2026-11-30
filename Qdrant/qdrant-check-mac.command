#!/bin/sh
# qdrant-check-mac.command
# Check Qdrant container and API.
# Usage: sh Qdrant/qdrant-check-mac.command
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
export PATH="/Applications/Docker.app/Contents/Resources/bin:$HOME/Applications/Docker.app/Contents/Resources/bin:$HOME/.docker/bin:$PATH"
echo "Check container"
docker compose -f docker-compose.yml ps
[ "$(docker inspect qdrant_cntr --format '{{.State.Status}}')" = running ]
echo "Check REST API"
curl -fsS http://127.0.0.1:6333/collections
printf '\n'
echo "Check dashboard"
curl -fsSI http://127.0.0.1:6333/dashboard
