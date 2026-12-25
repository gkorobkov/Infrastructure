@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call :findpython
if defined PYTHON_CMD goto run
where winget >nul 2>nul || goto missing
echo Installing Python 3 via WinGet...
winget install --id Python.Python.3.13 --exact --source winget --scope user
call :findpython
if not defined PYTHON_CMD goto missing
:run
%PYTHON_CMD% profile-server.py
if errorlevel 1 (
  pause
  exit /b 1
)
exit /b 0

:findpython
set "PYTHON_CMD="
py -3 -c "from http.server import ThreadingHTTPServer" >nul 2>nul && set "PYTHON_CMD=py -3"
if defined PYTHON_CMD exit /b 0
if exist "%LocalAppData%\Programs\Python\Python313\python.exe" (
  set PYTHON_CMD="%LocalAppData%\Programs\Python\Python313\python.exe"
  exit /b 0
)
python -c "from http.server import ThreadingHTTPServer" >nul 2>nul && set "PYTHON_CMD=python"
exit /b 0

:missing
echo Reopen this file after Python setup. If needed, install Python 3 from https://www.python.org/downloads/windows/
pause
exit /b 1
