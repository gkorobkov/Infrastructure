@echo off
rem Ask for a trusted origin, then run the existing proxy helper.
setlocal
set "PROXY_LAUNCHER_DIR=%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -NoExit -Command "$o = Read-Host 'Trusted browser origin (https://example.com), or Enter for loopback only'; if ($o) { & (Join-Path $env:PROXY_LAUNCHER_DIR 'proxy-start-win.ps1') --allow-origin $o } else { & (Join-Path $env:PROXY_LAUNCHER_DIR 'proxy-start-win.ps1') }"
