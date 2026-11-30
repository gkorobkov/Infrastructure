REM qdrant-dck-cmps-up-win.cmd
REM Starts the local Qdrant Docker Compose service.
REM Usage: run this script from any directory.
REM Example: Qdrant\qdrant-dck-cmps-up-win.cmd
@echo off

setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
set "COMPOSE_FILE=%SCRIPT_DIR%docker-compose.yml"
set "DOCKER_NETWORK_NAME=app-network"

echo docker network inspect "%DOCKER_NETWORK_NAME%"
docker network inspect "%DOCKER_NETWORK_NAME%" >nul 2>&1
if errorlevel 1 (
  echo docker network create "%DOCKER_NETWORK_NAME%"
  docker network create "%DOCKER_NETWORK_NAME%"
  if errorlevel 1 exit /b 1
)

echo docker compose -f "%COMPOSE_FILE%" up -d
docker compose -f "%COMPOSE_FILE%" up -d
if errorlevel 1 exit /b 1

echo docker compose -f "%COMPOSE_FILE%" ps
docker compose -f "%COMPOSE_FILE%" ps

endlocal
