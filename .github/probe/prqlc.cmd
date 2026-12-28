@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title prqlc
set W=%TEMP%\demo-prqlc
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
copy /y "%~dp0query.prql" . >nul
type query.prql
echo.
prqlc compile query.prql
pause >nul
