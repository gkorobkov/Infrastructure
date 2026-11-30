# Qdrant

Qdrant is a vector database for RAG, semantic search and embedding-based lookup. This directory deploys a local Docker Compose service with persistent storage.

## Prerequisites

Install and start [Docker Desktop](../Docker/README_Docker_Setup_ru.md) on Windows or macOS (Docker Engine with Compose v2 on Linux). Clone the repository or download and extract its ZIP; choose only one download method. Run commands from the repository root.

## Quick start — one command

| Action | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| Start | `.\Qdrant\qdrant-dck-cmps-up-win.cmd` | `sh Qdrant/qdrant-dck-cmps-up-mac.command` |
| Check | `.\Qdrant\qdrant-check-win.cmd` | `sh Qdrant/qdrant-check-mac.command` |
| Stop | `.\Qdrant\qdrant-dck-cmps-down-win.cmd` | `sh Qdrant/qdrant-dck-cmps-down-mac.command` |

The start launcher creates the shared network if missing and starts Compose. Wait for Qdrant to become ready before running the check. Stop preserves data.

## Alternative — manual commands

Run these instead of the launchers, not in addition to them.

Windows PowerShell:

```powershell
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
docker compose -f Qdrant/docker-compose.yml up -d
docker compose -f Qdrant/docker-compose.yml ps
curl.exe -fsS http://127.0.0.1:6333/collections
```

macOS / Linux:

```bash
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose -f Qdrant/docker-compose.yml up -d
docker compose -f Qdrant/docker-compose.yml ps
curl -fsS http://127.0.0.1:6333/collections
```

Manual stop (all platforms): `docker compose -f Qdrant/docker-compose.yml down`.

## Configuration

| Value | Purpose |
|---|---|
| `qdrant/qdrant:latest` | Docker image |
| `qdrant_dcsvc` | Compose service |
| `qdrant_cntr` | Container |
| `app-network` | Shared external network |
| `127.0.0.1:6333` | REST API and dashboard |
| `127.0.0.1:6334` | gRPC |
| `./Data:/qdrant/storage` | Default persistent bind mount; override with QDRANT_DATA_PATH inside the project directory |

The default data directory is relative to the Compose file. Preserve any existing custom data path when restarting; changing the path does not migrate data. Do not expose the unauthenticated service publicly.

## Service endpoints

- REST API: http://127.0.0.1:6333
- Dashboard: http://127.0.0.1:6333/dashboard
- Collections: http://127.0.0.1:6333/collections

For n8n on the same Docker network use `http://qdrant_cntr:6333`.

See [AI Agents Lab setup (Russian)](README_Qdrant_Setup_ru.md).
