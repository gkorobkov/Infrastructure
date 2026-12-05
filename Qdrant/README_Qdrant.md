# Table of contents

- [Qdrant](#qdrant)
  - [1. Download Infrastructure](#1-download-infrastructure)
    - [1.1. Option A — Git](#11-option-a--git)
    - [1.2. Option B — ZIP](#12-option-b--zip)
  - [2. Prepare Docker Desktop](#2-prepare-docker-desktop)
  - [3. Install and start Qdrant](#3-install-and-start-qdrant)
    - [3.1. Option A — Install and start Qdrant through Docker Desktop UI](#31-option-a--install-and-start-qdrant-through-docker-desktop-ui)
    - [3.2. Option B — Qdrant installation and start file](#32-option-b--qdrant-installation-and-start-file)
    - [3.3. Option C — Manual commands to install and start Qdrant](#33-option-c--manual-commands-to-install-and-start-qdrant)
  - [4. Verify and stop Qdrant](#4-verify-and-stop-qdrant)
  - [5. Configuration](#5-configuration)
  - [6. Service endpoints](#6-service-endpoints)
  - [7. Troubleshooting](#7-troubleshooting)

# Qdrant

Qdrant is a vector database for RAG, semantic search and embedding-based lookup. This directory deploys a local Docker Compose service with persistent storage.

## 1. Download Infrastructure

If Infrastructure is already downloaded, reuse the existing copy and update it if needed using the method originally used. Choose **only one** method: [A — Git](#11-option-a--git) or [B — ZIP](#12-option-b--zip).

### 1.1. Option A — Git

**If the repository has already been cloned:** open Terminal (macOS/Linux) or PowerShell (Windows) in the root of your existing `Infrastructure` repository and run:

```bash
git pull --ff-only
```

If Git reports a conflict or local changes, preserve your changes and resolve the issue before continuing.

**If you do not have the repository yet:** run the following from the desired parent directory:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

### 1.2. Option B — ZIP

Open [Infrastructure](https://github.com/gkorobkov/Infrastructure), select Code → Download ZIP or [download the archive](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip), extract it, and open Infrastructure-main in Finder or Explorer. Download the whole repository once.

If you previously downloaded a ZIP and need an update, download the latest archive and extract it into a separate directory. Do not overwrite local settings or data. `git pull` does not apply to a ZIP copy.

## 2. Prepare Docker Desktop

Install and start [Docker Desktop](../Docker/README_Docker_Setup_ru.md) on macOS or Windows (Docker Engine with Compose v2 on Linux). If already installed, do not reinstall it. Run commands from the repository root unless noted.

## 3. Install and start Qdrant

**Choose only one installation method (A, B or C). Do not run all three.**

- [Option A — Docker Desktop UI (standalone container)](#31-option-a--install-and-start-qdrant-through-docker-desktop-ui).
- [Option B — installation and start file (Docker Compose)](#32-option-b--qdrant-installation-and-start-file).
- [Option C — manual Docker Compose commands](#33-option-c--manual-commands-to-install-and-start-qdrant).

After successful startup, proceed to verification.

### 3.1. Option A — Install and start Qdrant through Docker Desktop UI

For a new installation, open Docker Desktop and wait for the engine. Select **Docker Hub** in the Docker Desktop sidebar, search for [qdrant/qdrant](https://hub.docker.com/r/qdrant/qdrant) and pull the latest tag (use Quick search if the Docker Hub view is not available), then open Images → Local and select Run. Expand Optional settings and enter container name qdrant_cntr, host ports 6333 and 6334 for their corresponding TCP container ports, and a persistent bind mount from an absolute local data directory to /qdrant/storage. Use an empty Qdrant/.vlm_data if available, or create a standalone data directory outside the Git repository, for example Documents/Qdrant/data, in Finder or Explorer. Do not select unrelated data. On Windows, see [Qdrant storage compatibility requirements](https://qdrant.tech/documentation/install/) if bind mounts fail.

Before Run, ensure published ports are localhost-only: use Docker Desktop's local-only port binding option if available, or Settings → Docker Engine, add the top-level JSON property `"ip": "127.0.0.1"` without overwriting existing settings, then Apply & restart. This sets the default for the bridge network and may interrupt other workloads. If you cannot ensure loopback binding, use the launch file below instead. After Run, inspect NetworkSettings.Ports in Containers → Inspect; if HostIp is 0.0.0.0 or ::, stop the container and correct the binding. See [Docker Images UI](https://docs.docker.com/desktop/use-desktop/images/) and [port publishing](https://docs.docker.com/engine/network/port-publishing/).

Wait for Running, open http://localhost:6333/dashboard and http://localhost:6333/collections. For an existing deployment, use Start/Stop in Containers, inspect logs and avoid deleting data.

This UI-only option creates a standalone container, not the repository's Compose stack or app-network. Choose only one installation method. Before switching, stop the old container, preserve the bind-mounted data and back up and migrate the data into Qdrant/.vlm_data or another supported component-local path specified in .env; remove only the old container if necessary to free its name. For the full networked setup use the following launch file.

### 3.2. Option B — Qdrant installation and start file

| macOS | Windows |
|---|---|
| [qdrant-dck-cmps-up-mac.command](qdrant-dck-cmps-up-mac.command) | [qdrant-dck-cmps-up-win.cmd](qdrant-dck-cmps-up-win.cmd) |

Double-click the corresponding .command or .cmd file in Finder or Explorer. The start launcher copies .env.example to .env only if missing, creates the shared network, starts Compose, waits for REST readiness, and opens the dashboard. Expect Qdrant is ready and the dashboard opening.

### 3.3. Option C — Manual commands to install and start Qdrant

Run these instead of the UI or launch files, not in addition to them. Complete steps 1–2 and open the repository root.

macOS / Linux:

```bash
cd Qdrant
[ -f .env ] || cp .env.example .env
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose --env-file .env -f docker-compose.yml up -d
```

Windows PowerShell:

```powershell
cd Qdrant
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
docker compose --env-file .env -f docker-compose.yml up -d
```

Docker pulls the image when needed. Proceed to verification.

## 4. Verify and stop Qdrant

For any option, open Docker Desktop → Containers, check Running and Logs, and open the [dashboard](http://localhost:6333/dashboard) and [collections](http://localhost:6333/collections). To stop option A use Stop in Docker Desktop, not Delete.

For options B and C, the following files are available for double-clicking in the Qdrant directory:

| Action | macOS | Windows |
|---|---|---|
| Check | [qdrant-check-mac.command](qdrant-check-mac.command) | [qdrant-check-win.cmd](qdrant-check-win.cmd) |
| Stop | [qdrant-dck-cmps-down-mac.command](qdrant-dck-cmps-down-mac.command) | [qdrant-dck-cmps-down-win.cmd](qdrant-dck-cmps-down-win.cmd) |

Or run from the Qdrant directory:

```bash
docker compose --env-file .env -f docker-compose.yml ps
curl -fsS http://127.0.0.1:6333/collections
```

Use curl.exe in Windows PowerShell. Expect a JSON collection list. Manual stop (options B and C): `docker compose --env-file .env -f docker-compose.yml down`. Stop preserves data.

## 5. Configuration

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

## 6. Service endpoints

- REST API: http://127.0.0.1:6333
- Dashboard: http://127.0.0.1:6333/dashboard
- Collections: http://127.0.0.1:6333/collections

If n8n runs in Docker Desktop on the same macOS or Windows computer as Qdrant, first try `http://host.docker.internal:6333` in the Qdrant API credential's **Qdrant URL** field. Leave **API Key** empty for an unauthenticated local instance. Save and expect **Connection tested successfully**. If the test succeeds, no shared-network setup is required. If it fails, connect both containers to a shared user-defined Docker network and use `http://qdrant_cntr:6333` (or the actual Qdrant container name). Do not widen the published port binding. Use `http://localhost:6333` only when n8n runs directly on the same host, outside Docker. For cloud n8n, use Qdrant Cloud's endpoint and database API key. See the [Russian connection guide](README_Qdrant_Setup_ru.md#4-подключение-к-n8n) and [Docker Desktop networking](https://docs.docker.com/desktop/features/networking/networking-how-tos/#connect-a-container-to-a-service-on-the-host).

## 7. Troubleshooting

If Docker is not ready, start Docker Desktop. If the port is occupied, check the existing container. If collections disappear, verify the bind mount and restore the previous path before making changes.

See [AI Agents Lab setup (Russian)](README_Qdrant_Setup_ru.md).
