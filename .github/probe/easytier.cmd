@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title easytier
set W=%TEMP%\demo-easytier
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
start "" /b easytier-core --no-tun --hostname server --network-name home --network-secret test -i 10.1.1.1 >core1.log 2>&1
ping -n 4 127.0.0.1 >nul
for /f "delims=" %%a in ('powershell -NoProfile -Command "(Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1).IPv4Address.IPAddress"') do set IP=%%a
start "" /b easytier-core --no-tun --hostname laptop --network-name home --network-secret test -i 10.1.1.2 -l tcp://0.0.0.0:12010 -r 15999 -p tcp://%IP%:11010 >core2.log 2>&1
ping -n 12 127.0.0.1 >nul
easytier-core --version
easytier-cli peer
pause >nul
