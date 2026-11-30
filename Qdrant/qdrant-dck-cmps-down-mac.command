#!/bin/sh
# qdrant-dck-cmps-down-mac.command
# Stop Qdrant without deleting data.
# Usage: sh Qdrant/qdrant-dck-cmps-down-mac.command
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
echo "Stop Qdrant"
docker compose -f docker-compose.yml down
