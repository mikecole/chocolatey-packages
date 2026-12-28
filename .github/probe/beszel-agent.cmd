@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title beszel-agent
set W=%TEMP%\demo-beszel-agent
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
ssh-keygen -q -t ed25519 -N "" -f key <nul
set /p KEY=<key.pub
beszel-agent --version
start "" /b beszel-agent -key "%KEY%"
ping -n 5 127.0.0.1 >nul
beszel-agent health
pause >nul
