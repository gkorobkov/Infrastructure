# Table of contents

- [Infrastructure](#infrastructure)
  - [n8n](#n8n)
  - [tunnels](#tunnels)
  - [proxy](#proxy)
  - [Qdrant](#qdrant)

# Infrastructure

Infrastructure setup scripts, configuration templates and runbooks.

## n8n

Local n8n deployment on Windows 11 with Docker Desktop, persistent storage and automatic configuration.

See [n8n setup and usage](n8n/n8n-readme.md).

## tunnels

Public HTTPS tunnels to local HTTP applications through Cloudflare Quick Tunnel, ngrok and localtunnel.

See [tunnel setup and runbooks](tunnels/tunnels-readme.md).

## proxy

Secure universal loopback HTTP proxy for optional browser API forwarding without Docker or per-provider configuration.

See [proxy setup and usage](proxy/proxy-readme.md).

## Qdrant

Local Qdrant vector database deployment with Docker Compose and persistent storage for RAG, semantic search and embedding-based lookup.

See [Qdrant setup and usage](Qdrant/README_Qdrant.md) and [Qdrant and Proxy setup for AI Agents Lab (Russian)](Qdrant/Qdrant-and-Proxy-Setup.md).
