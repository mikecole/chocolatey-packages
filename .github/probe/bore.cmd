@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title bore
set W=%TEMP%\demo-bore
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
echo ^<h1^>Hello^</h1^>>index.html
start "" /b python -m http.server 8000 --bind 127.0.0.1 >nul 2>&1
start "" /b bore server --min-port 9000 --max-port 9000
ping -n 3 127.0.0.1 >nul
start "" /b bore local 8000 --to localhost --port 9000
ping -n 4 127.0.0.1 >nul
curl -s http://localhost:9000/index.html
pause >nul
