# Table of contents

[Русская версия / Russian](README_ru.md)

- [Infrastructure](#infrastructure)
  - [Docker](#docker)
  - [n8n](#n8n)
  - [tunnels](#tunnels)
  - [proxy](#proxy)
  - [Qdrant](#qdrant)
  - [profile](#profile)

# Infrastructure

Infrastructure setup scripts, configuration templates and runbooks.

Download Infrastructure first (clone or ZIP; choose one). See [download instructions](README_ru.md#1-скачивание-infrastructure). Then install Docker Desktop if you intend to run local n8n or Qdrant. In each component guide, complete common prerequisites, then choose just one available installation option under the shared installation section. Then set up only the components you need; n8n and Qdrant can be deployed independently. Universal HTTP Proxy and tunnel tools do not require Docker themselves. Cloud n8n and Qdrant Cloud do not require local Docker.

## Docker

Docker Desktop installation for macOS (Apple Silicon and Intel) and Windows.

See [Docker setup (Russian)](Docker/README_Docker_Setup_ru.md) or the official [macOS](https://docs.docker.com/desktop/setup/install/mac-install/) and [Windows](https://docs.docker.com/desktop/setup/install/windows-install/) guides.

## n8n

Local n8n deployment on macOS and Windows 11 with Docker Desktop, persistent storage and automatic configuration.

See [n8n setup and usage](n8n/README_n8n.md) and [n8n setup (Russian)](n8n/README_n8n_Setup_ru.md).

## tunnels

Public HTTPS tunnels to local HTTP applications through Cloudflare Quick Tunnel, ngrok and localtunnel.

See [tunnel setup and runbooks (Russian)](tunnels/README_tunnels_Setup_ru.md).

## proxy

Secure universal loopback HTTP proxy for optional browser API forwarding without Docker or per-provider configuration.

See [proxy setup and usage](proxy/README_proxy.md) and [Proxy setup (Russian)](proxy/README_proxy_Setup_ru.md).

## Qdrant

Local Qdrant vector database deployment with Docker Compose and persistent storage for RAG, semantic search and embedding-based lookup.

See [Qdrant setup and usage](Qdrant/README_Qdrant.md) and [Qdrant setup (Russian)](Qdrant/README_Qdrant_Setup_ru.md).

Local container launchers use a component-local `.env` (created from `.env.example` if absent) and default to `./.vlm_data` for persistent data. Existing data is not automatically migrated.

## profile

Read-only local HTTP service for practicing tool calls with a fictional profile. Runs with Python 3 and no additional packages.

See [profile setup and commands (Russian)](profile/README_profile_Setup_ru.md).
