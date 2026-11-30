@echo off
rem Interactive arrow-key tunnel selector. Double-click or run from any directory.
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tunnels-menu-start-win.ps1"
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" echo Tunnel launcher exited with code %RESULT%.
echo.
pause
exit /b %RESULT%
