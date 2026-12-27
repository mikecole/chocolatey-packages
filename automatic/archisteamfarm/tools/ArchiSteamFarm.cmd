@echo off
rem Keeps the settings out of the program folder, which is replaced in upgrades and not writable for everyone
setlocal
if not defined ASF_PATH set "ASF_PATH=%APPDATA%\ArchiSteamFarm"
if not exist "%ASF_PATH%\config" mkdir "%ASF_PATH%\config"
if not exist "%ASF_PATH%\config\ASF.json" echo {"UpdatePeriod": 0}> "%ASF_PATH%\config\ASF.json"
"%~dp0app\ArchiSteamFarm.exe" %*
