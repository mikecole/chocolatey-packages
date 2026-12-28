@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title lnav
set W=%TEMP%\demo-lnav
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
for /l %%i in (10,1,59) do @echo 2026-12-28T10:%%i:01.000 INFO  request handled in %%i ms>>app.log
echo 2026-12-28T10:30:05.000 ERROR database connection lost>>app.log
echo 2026-12-28T10:31:05.000 WARNING trying again>>app.log
for /l %%i in (10,1,59) do @echo 2026-12-28T10:%%i:30.000 INFO  mail sent to user %%i>>server.log
lnav app.log server.log
pause >nul
