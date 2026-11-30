@echo off
rem Select one existing Windows tunnel launcher, without changing its safety checks.
setlocal
echo A tunnel exposes the entire selected local HTTP server publicly.
echo Start and secure the local application first.
choice /C YN /M "Continue"
if errorlevel 2 exit /b 1
echo 1. Cloudflare  2. ngrok  3. localtunnel
choice /C 123 /M "Select provider"
if errorlevel 3 goto :lt
if errorlevel 2 goto :ng
set "SCRIPT=tunnels-start-cloudflare.ps1"
goto :run
:ng
set "SCRIPT=tunnels-start-ngrok.ps1"
goto :run
:lt
set "SCRIPT=tunnels-start-localtunnel.ps1"
:run
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0%SCRIPT%"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
