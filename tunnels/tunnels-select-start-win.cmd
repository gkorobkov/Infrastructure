@echo off
rem Number-based tunnel selector. Enter confirms every choice.
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tunnels-select-start-win.ps1"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
