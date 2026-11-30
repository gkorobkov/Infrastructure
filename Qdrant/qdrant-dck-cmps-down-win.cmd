REM qdrant-dck-cmps-down-win.cmd
REM Stops and removes the local Qdrant Docker Compose service without deleting persisted storage.
REM Usage: run this script from any directory after Qdrant has been started.
REM Example: Qdrant\qdrant-dck-cmps-down-win.cmd
@echo off

setlocal EnableExtensions

pushd "%~dp0" || exit /b 1
set "SCRIPT_DIR=%~dp0"
set "COMPOSE_FILE=%SCRIPT_DIR%docker-compose.yml"

echo docker compose -f "%COMPOSE_FILE%" down
docker compose -f "%COMPOSE_FILE%" down

set "RESULT=%ERRORLEVEL%"
popd
pause
exit /b %RESULT%
