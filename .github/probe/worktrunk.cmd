@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title worktrunk
set W=%TEMP%\demo-worktrunk
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
git init -q -b main shop
cd shop
git -c user.name=Test -c user.email=test@example.com commit -q --allow-empty -m "First commit"
git config user.name Test
git config user.email test@example.com
git-wt switch --create new-logo --no-cd
git-wt switch --create fix-login --no-cd
git-wt list
pause >nul
