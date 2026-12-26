@echo off
rem Legacy entry point. All browser origins are accepted; no prompt is needed.
call "%~dp0proxy-start-win.cmd" %*
exit /b %ERRORLEVEL%
