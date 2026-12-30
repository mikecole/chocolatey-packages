@echo off
rem Starts Wiki.js in this window, with the configuration in ProgramData
setlocal
if not defined CONFIG_FILE set "CONFIG_FILE=%ProgramData%\Wiki.js\config.yml"
set "PATH=%PATH%;%ProgramFiles%\nodejs"
cd /d "%ProgramFiles%\Wiki.js" || exit /b 1
node --no-experimental-webstorage "%ProgramFiles%\Wiki.js\backend"
