@echo off
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js 18 or newer is required.
  pause
  exit /b 1
)
echo Starting Kanicraft 0.2.9 at http://localhost:8080
node web-server.mjs
pause
