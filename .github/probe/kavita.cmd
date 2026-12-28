@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title kavita
set W=%TEMP%\demo-kavita
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
start "" "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Kavita.lnk"
ping -n 21 127.0.0.1 >nul
start msedge --no-first-run --window-size=1000,700 --window-position=0,0 --app=http://localhost:5000
exit
pause >nul
