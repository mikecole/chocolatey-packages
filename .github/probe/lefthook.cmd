@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title lefthook
set W=%TEMP%\demo-lefthook
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
git init -q -b main shop
cd shop
git config user.name Test
git config user.email test@example.com
copy /y "%~dp0lefthook.yml" . >nul
lefthook version
lefthook install
git add lefthook.yml
git commit -m "First commit"
pause >nul
