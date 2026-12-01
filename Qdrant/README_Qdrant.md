# Qdrant

Qdrant is a vector database for RAG, semantic search and embedding-based lookup. This directory deploys a local Docker Compose service with persistent storage.

## Prerequisites

Install and start [Docker Desktop](../Docker/README_Docker_Setup_ru.md) on Windows or macOS (Docker Engine with Compose v2 on Linux). Clone the repository or download and extract its ZIP; choose only one download method. Run commands from the repository root.

## UI

Use Docker Desktop → Containers to start/stop an existing Qdrant deployment and inspect logs. Open the dashboard in your browser. For initial deployment of this repository's Compose configuration, use the launcher below.

## Qdrant start, check and stop files

| Action | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| Start | `.\Qdrant\qdrant-dck-cmps-up-win.cmd` | `sh Qdrant/qdrant-dck-cmps-up-mac.command` |
| Check | `.\Qdrant\qdrant-check-win.cmd` | `sh Qdrant/qdrant-check-mac.command` |
| Stop | `.\Qdrant\qdrant-dck-cmps-down-win.cmd` | `sh Qdrant/qdrant-dck-cmps-down-mac.command` |

Double-click the corresponding .command or .cmd file in Finder or Explorer. The start launcher copies .env.example to .env only if missing, creates the shared network, starts Compose, waits for REST readiness, and opens the dashboard. Wait for Qdrant to become ready before running the check. Stop preserves data.

## Commands to start, check and stop Qdrant

Run these instead of the launchers, not in addition to them.

Windows PowerShell:

```powershell
cd Qdrant
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
docker compose --env-file .env -f docker-compose.yml up -d
docker compose --env-file .env -f docker-compose.yml ps
curl.exe -fsS http://127.0.0.1:6333/collections
```

macOS / Linux:

```bash
cd Qdrant
[ -f .env ] || cp .env.example .env
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose --env-file .env -f docker-compose.yml up -d
docker compose --env-file .env -f docker-compose.yml ps
curl -fsS http://127.0.0.1:6333/collections
```

Manual stop (all platforms): `docker compose --env-file .env -f docker-compose.yml down`.

## Configuration

| Value | Purpose |
|---|---|
| `qdrant/qdrant:latest` | Docker image |
| `qdrant_dcsvc` | Compose service |
| `qdrant_cntr` | Container |
| `app-network` | Shared external network |
| `127.0.0.1:6333` | REST API and dashboard |
| `127.0.0.1:6334` | gRPC |
| `./.vlm_data:/qdrant/storage` | Default persistent bind mount; override with QDRANT_DATA_PATH inside the project directory |

The default data directory is relative to the Compose file. Existing Qdrant/Data contents are not migrated automatically; set QDRANT_DATA_PATH=./Data in .env to retain them until you migrate manually. Preserve any existing custom data path when restarting; changing the path does not migrate data. Do not expose the unauthenticated service publicly.

## Service endpoints

- REST API: http://127.0.0.1:6333
- Dashboard: http://127.0.0.1:6333/dashboard
- Collections: http://127.0.0.1:6333/collections

For n8n on the same Docker network use `http://qdrant_cntr:6333`.

## Troubleshooting

If Docker is not ready, start Docker Desktop. If the port is occupied, check the existing container. If collections disappear, verify the bind mount and restore the previous path before making changes.

See [AI Agents Lab setup (Russian)](README_Qdrant_Setup_ru.md).
