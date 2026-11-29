REM check-qdrant.cmd
REM Checks the local Qdrant container, REST endpoint, and dashboard URL.
REM Usage: run this script after starting Qdrant with Qdrant\docker-compose-up.cmd.
REM Example: Qdrant\check-qdrant.cmd
@echo off

setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
set "COMPOSE_FILE=%SCRIPT_DIR%docker-compose.yml"
set "QDRANT_CONTAINER_NAME=qdrant_cntr"
set "QDRANT_REST_URL=http://127.0.0.1:6333"
set "QDRANT_DASHBOARD_URL=http://127.0.0.1:6333/dashboard"

echo docker compose -f "%COMPOSE_FILE%" ps
docker compose -f "%COMPOSE_FILE%" ps

echo docker inspect "%QDRANT_CONTAINER_NAME%" --format "{{.State.Status}}"
docker inspect "%QDRANT_CONTAINER_NAME%" --format "{{.State.Status}}"

echo curl.exe -fsS "%QDRANT_REST_URL%"
curl.exe -fsS "%QDRANT_REST_URL%"
if errorlevel 1 exit /b 1

echo curl.exe -I "%QDRANT_DASHBOARD_URL%"
curl.exe -I "%QDRANT_DASHBOARD_URL%"

endlocal
