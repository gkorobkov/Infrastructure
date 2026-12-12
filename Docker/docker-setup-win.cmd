@echo off
rem Guide Docker Desktop installation and verify the engine.
setlocal EnableExtensions
where docker >nul 2>&1
if errorlevel 1 (
  echo Docker Desktop or its CLI is missing. Follow the official Windows installer and WSL 2 instructions.
  choice /C YN /M "Open the official Docker installation page"
  if errorlevel 2 goto :fail
  start "" "https://docs.docker.com/desktop/setup/install/windows-install/"
  echo Install Docker Desktop, complete onboarding and restart Windows if requested.
  echo After installation run this file again; a new window is needed to refresh PATH.
  pause
  exit /b 0
)
echo Goal: Start Docker Desktop if needed
docker info >nul 2>&1
if errorlevel 1 (
  if exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" start "" "%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
  if exist "%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe" start "" "%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe"
)
echo Goal: Wait for Docker Engine
for /L %%I in (1,1,120) do (
  docker info >nul 2>&1
  if not errorlevel 1 goto :ready
  echo Waiting for Docker Desktop...
  timeout /t 5 /nobreak >nul
)
goto :enginefail
:ready
echo Goal: Verify Docker and Compose
docker --version || goto :fail
docker compose version || goto :fail
echo Goal: Download the official hello-world image
docker pull hello-world || goto :pullfail
echo Goal: Verify container creation and execution
docker run --rm --pull=never hello-world || goto :runfail
echo Docker is ready.
pause
exit /b 0
:pullfail
echo ERROR: Image download failed. Check internet, DNS, Docker Hub access and Docker Desktop proxy settings.
goto :fail
:runfail
echo ERROR: Container execution failed. Check the Docker error above and Docker Desktop Troubleshoot.
goto :fail
:enginefail
echo ERROR: Docker Engine did not start. Check Task Manager - Performance - CPU - Virtualization, WSL 2 and Virtual Machine Platform.
wsl --status
wsl --version
goto :fail
:fail
echo See Docker/README_Docker_Setup_ru.md - Troubleshooting.
echo ERROR: Complete Docker Desktop installation and onboarding; then rerun.
pause
exit /b 1
