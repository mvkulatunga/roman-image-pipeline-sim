@echo off
rem Double-click this file to run the simulator on your own computer.
rem It starts a small local web server and opens your browser.
rem Close this window to stop it.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\serve.ps1"
if errorlevel 1 (
  echo.
  echo Something went wrong starting the server. Opening the file directly instead.
  start "" "%~dp0index.html"
  pause
)
