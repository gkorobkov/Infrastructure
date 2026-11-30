REM qdrant-check-win.cmd
REM Checks the local Qdrant container, REST endpoint, and dashboard URL.
REM Usage: run this script after starting Qdrant with Qdrant\qdrant-dck-cmps-up-win.cmd.
REM Example: Qdrant\qdrant-check-win.cmd
@echo off

setlocal EnableExtensions

pushd "%~dp0" || exit /b 1
set "SCRIPT_DIR=%~dp0"
set "COMPOSE_FILE=%SCRIPT_DIR%docker-compose.yml"
set "QDRANT_CONTAINER_NAME=qdrant_cntr"
set "QDRANT_REST_URL=http://127.0.0.1:6333"
set "QDRANT_DASHBOARD_URL=http://127.0.0.1:6333/dashboard"

echo docker compose -f "%COMPOSE_FILE%" ps
docker compose -f "%COMPOSE_FILE%" ps

echo docker inspect "%QDRANT_CONTAINER_NAME%" --format "{{.State.Status}}"
docker inspect "%QDRANT_CONTAINER_NAME%" --format "{{.State.Status}}"
if errorlevel 1 goto :failed

echo curl.exe -fsS "%QDRANT_REST_URL%"
curl.exe -fsS "%QDRANT_REST_URL%"
if errorlevel 1 exit /b 1

echo curl.exe -fsSI "%QDRANT_DASHBOARD_URL%"
curl.exe -I "%QDRANT_DASHBOARD_URL%"

set "RESULT=%ERRORLEVEL%"
popd
pause
exit /b %RESULT%

:failed
popd
echo ERROR: Qdrant check failed.
pause
exit /b 1
