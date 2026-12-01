# Qdrant

Qdrant is a vector database for RAG, semantic search and embedding-based lookup. This directory deploys a local Docker Compose service with persistent storage.

## 1. Download Infrastructure

If Infrastructure is already downloaded, skip this step. Choose **only one** download method.

**Option A — Git:** run from the desired parent directory:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

**Option B — ZIP:** open [Infrastructure](https://github.com/gkorobkov/Infrastructure), select Code → Download ZIP or [download the archive](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip), extract it, and open Infrastructure-main in Finder or Explorer. Download the whole repository once.

## 2. Prepare Docker Desktop

Install and start [Docker Desktop](../Docker/README_Docker_Setup_ru.md) on macOS or Windows (Docker Engine with Compose v2 on Linux). If already installed, do not reinstall it. Run commands from the repository root unless noted.

## 3. Install and start Qdrant

**Choose only one installation method (A, B or C). Do not run all three.**

- Option A — Docker Desktop UI (standalone container).
- Option B — installation and start file (Docker Compose).
- Option C — manual Docker Compose commands.

After successful startup, proceed to verification.

### 3.1. Option A — Install and start Qdrant through Docker Desktop UI

For a new installation, open Docker Desktop and wait for the engine. Find qdrant/qdrant in the image search, pull the latest tag, then open Images → Local and select Run. Expand Optional settings and enter container name qdrant_cntr, host ports 6333 and 6334 for their corresponding TCP container ports, and a persistent bind mount from an absolute local data directory to /qdrant/storage. Use an empty Qdrant/.vlm_data if available, or create a standalone data directory outside the Git repository, for example Documents/Qdrant/data, in Finder or Explorer. Do not select unrelated data. On Windows, see [Qdrant storage compatibility requirements](https://qdrant.tech/documentation/install/) if bind mounts fail.

Before Run, ensure published ports are localhost-only: use Docker Desktop's local-only port binding option if available, or Settings → Docker Engine, add the top-level JSON property `"ip": "127.0.0.1"` without overwriting existing settings, then Apply & restart. This sets the default for the bridge network and may interrupt other workloads. If you cannot ensure loopback binding, use the launch file below instead. After Run, inspect NetworkSettings.Ports in Containers → Inspect; if HostIp is 0.0.0.0 or ::, stop the container and correct the binding. See [Docker Images UI](https://docs.docker.com/desktop/use-desktop/images/) and [port publishing](https://docs.docker.com/engine/network/port-publishing/).

Wait for Running, open http://localhost:6333/dashboard and http://localhost:6333/collections. For an existing deployment, use Start/Stop in Containers, inspect logs and avoid deleting data.

This UI-only option creates a standalone container, not the repository's Compose stack or app-network. Choose only one installation method. Before switching, stop the old container, preserve the bind-mounted data and back up and migrate the data into Qdrant/.vlm_data or another supported component-local path specified in .env; remove only the old container if necessary to free its name. For the full networked setup use the following launch file.

### 3.2. Option B — Qdrant installation, start, check and stop files

| Action | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| Start | `.\Qdrant\qdrant-dck-cmps-up-win.cmd` | `sh Qdrant/qdrant-dck-cmps-up-mac.command` |
| Check | `.\Qdrant\qdrant-check-win.cmd` | `sh Qdrant/qdrant-check-mac.command` |
| Stop | `.\Qdrant\qdrant-dck-cmps-down-win.cmd` | `sh Qdrant/qdrant-dck-cmps-down-mac.command` |

Double-click the corresponding .command or .cmd file in Finder or Explorer. The start launcher copies .env.example to .env only if missing, creates the shared network, starts Compose, waits for REST readiness, and opens the dashboard. Wait for Qdrant to become ready before running the check. Stop preserves data.

### 3.3. Option C — Manual commands to install, start, check and stop Qdrant

Run these instead of the UI or launch files, not in addition to them. On a fresh machine, start Docker Desktop and download Infrastructure first.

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

## 4. Configuration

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

## 5. Service endpoints

- REST API: http://127.0.0.1:6333
- Dashboard: http://127.0.0.1:6333/dashboard
- Collections: http://127.0.0.1:6333/collections

For n8n on the same Docker network use `http://qdrant_cntr:6333`.

## 6. Troubleshooting

If Docker is not ready, start Docker Desktop. If the port is occupied, check the existing container. If collections disappear, verify the bind mount and restore the previous path before making changes.

See [AI Agents Lab setup (Russian)](README_Qdrant_Setup_ru.md).
