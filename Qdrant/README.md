# Qdrant

Qdrant is a vector database for RAG, semantic search, and embedding-based lookup.
This folder starts a single local Docker Compose service with persistent storage.

## Files

- [`docker-compose.yml`](./docker-compose.yml) starts `qdrant_dcsvc`.
- [`docker-compose-up.cmd`](./docker-compose-up.cmd) starts Qdrant on Windows.
- [`docker-compose-down.cmd`](./docker-compose-down.cmd) stops Qdrant on Windows.
- [`check-qdrant.cmd`](./check-qdrant.cmd) verifies the container and HTTP endpoints on Windows.

## Fixed Values

These values are fixed in [`docker-compose.yml`](./docker-compose.yml):

| Value | Purpose |
| --- | --- |
| `qdrant/qdrant:latest` | Docker image. |
| `qdrant_dcsvc` | Docker Compose service. |
| `qdrant_cntr` | Docker container. |
| `app-network` | External Docker network. |
| `6333:6333` | REST API and dashboard port mapping. |
| `6334:6334` | gRPC port mapping. |
| `./Data:/qdrant/storage` | Persistent storage mount. |

## Quick Start

Create the shared Docker network if it does not already exist.

```powershell
# Windows PowerShell from the repository root
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
```

```bash
# Linux shell from the repository root
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
```

Start Qdrant.

```powershell
# Windows PowerShell from the repository root
.\Qdrant\docker-compose-up.cmd
```

```bash
# Linux shell from the repository root
docker compose -f ./Qdrant/docker-compose.yml up -d
```

## How To Verify Manually

Run the Windows verification script.

```powershell
# Windows PowerShell from the repository root
.\Qdrant\check-qdrant.cmd
```

Or check manually.

```powershell
# Windows PowerShell from the repository root
docker inspect qdrant_cntr --format "{{.State.Status}}"
curl.exe -fsS http://127.0.0.1:6333
curl.exe -I http://127.0.0.1:6333/dashboard
```

```bash
# Linux shell from the repository root
docker inspect qdrant_cntr --format "{{.State.Status}}"
curl -fsS http://127.0.0.1:6333
curl -I http://127.0.0.1:6333/dashboard
```

Expected result:

- container state is `running`;
- REST endpoint returns Qdrant service metadata;
- dashboard endpoint returns an HTTP response.

## Service Endpoints

Use these fixed local endpoints when connecting applications:

- REST API: `http://127.0.0.1:6333`
- Dashboard: `http://127.0.0.1:6333/dashboard`
- gRPC: `127.0.0.1:6334`

## Stop

```powershell
# Windows PowerShell from the repository root
.\Qdrant\docker-compose-down.cmd
```

```bash
# Linux shell from the repository root
docker compose -f ./Qdrant/docker-compose.yml down
```

The command does not delete `./Qdrant/Data`.
