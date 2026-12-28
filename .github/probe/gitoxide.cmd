@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title gitoxide
set W=%TEMP%\demo-gitoxide
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
gix clone --depth 20 https://github.com/mikecole/chocolatey-packages demo >nul 2>&1
cd demo
echo hello>new-file.txt
echo change>>README.md
gix --version
gix status
ein tool hours
pause >nul
