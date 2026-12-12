#!/bin/sh
# Guide Docker Desktop installation, launch it and verify the engine.
set -eu
export PATH="/Applications/Docker.app/Contents/Resources/bin:$HOME/Applications/Docker.app/Contents/Resources/bin:$HOME/.docker/bin:$PATH"
echo "Goal: Check Docker Desktop and CLI"
if ! command -v docker >/dev/null 2>&1; then
  echo "Docker Desktop is missing. Install the matching Apple Silicon/Intel version."
  printf 'Open official installer page? [y/N] '
  read -r answer || exit 1
  case "$answer" in y|Y) open https://docs.docker.com/desktop/setup/install/mac-install/ ;; *) exit 1 ;; esac
  printf 'Install Docker Desktop, finish onboarding, then press Enter: '
  read -r answer || exit 1
fi
echo "Goal: Open Docker Desktop; review any system/license prompts"
open -a Docker
i=0
until docker info >/dev/null 2>&1; do
  i=$((i+1)); [ "$i" -lt 120 ] || { echo "Docker Engine timeout. Finish onboarding and rerun."; exit 1; }
  echo "Waiting for Docker Engine..."
  sleep 5
done
echo "Goal: Verify Docker and Compose"
docker --version
docker compose version
echo "Goal: Download the official hello-world image"
if ! docker pull hello-world; then
  echo "ERROR: Image download failed. Check internet, DNS, Docker Hub and Docker Desktop proxy settings."
  exit 1
fi
echo "Goal: Verify container creation and execution"
if ! docker run --rm --pull=never hello-world; then
  echo "ERROR: Container execution failed. See Docker/README_Docker_Setup_ru.md - Troubleshooting."
  exit 1
fi
echo "Docker is ready."
