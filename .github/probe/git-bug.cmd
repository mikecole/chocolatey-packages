@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title git-bug
set W=%TEMP%\demo-git-bug
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
git init -q -b main shop
cd shop
git config user.name Test
git config user.email test@example.com
git commit -q --allow-empty -m First
git bug user new -n "Test User" -e test@example.com --non-interactive
git bug bug new -t "The logo is too small" -m "It can't be read on a phone." --non-interactive
git bug bug new -t "Login fails with a long password" -m "More than 64 characters don't work." --non-interactive
git bug bug new -t "Add a dark theme" -m "Please." --non-interactive
git bug termui
pause >nul
