@echo off
setlocal EnableExtensions
rem Diagnostics only. No installation or elevation.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0docker-check-win.ps1"
set "RC=%ERRORLEVEL%"
echo.
echo Diagnostic exit code: %RC%
pause
exit /b %RC%
