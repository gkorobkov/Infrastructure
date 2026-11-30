#!/bin/sh
# qdrant-dck-cmps-up-mac.command
# Start Qdrant with persistent storage.
# Usage: sh Qdrant/qdrant-dck-cmps-up-mac.command
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
echo "Check Docker Engine"
docker info >/dev/null
echo "Check shared Docker network"
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
echo "Start Qdrant"
docker compose -f docker-compose.yml up -d
docker compose -f docker-compose.yml ps
