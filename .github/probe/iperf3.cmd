@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
mode con: cols=100 lines=32
title iperf3
start "" /b iperf3 -s >nul
ping -n 3 127.0.0.1 >nul
prompt $G$S
cls
echo ^> iperf3 -c 127.0.0.1 -t 5
iperf3 -c 127.0.0.1 -t 5
pause >nul
