@echo off
rem Start Qdrant; create .env only if missing.
setlocal EnableExtensions
pushd "%~dp0" || exit /b 1
echo Goal: Check Docker Engine
docker info >nul 2>&1 || goto :fail
if not exist ".env" (
  echo Goal: Create .env from .env.example
  copy /-Y ".env.example" ".env" >nul || goto :fail
)
echo Goal: Check/create app-network
docker network inspect app-network >nul 2>&1
if errorlevel 1 (
  docker network create app-network || goto :fail
)
echo Goal: Start Qdrant
docker compose --env-file .env -f docker-compose.yml up -d || goto :fail
docker compose --env-file .env -f docker-compose.yml ps || goto :fail
echo Goal: Wait for Qdrant REST API
for /L %%I in (1,1,60) do (
  curl.exe -fsS --max-time 3 http://127.0.0.1:6333/readyz >nul 2>&1
  if not errorlevel 1 goto :ready
  timeout /t 2 /nobreak >nul
)
goto :fail
:ready
echo Qdrant is ready: http://localhost:6333/dashboard
start "" "http://localhost:6333/dashboard"
popd
pause
exit /b 0
:fail
echo ERROR: Qdrant setup failed. Check Docker Desktop and container logs.
popd
pause
exit /b 1
