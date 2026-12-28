@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title gh-dash
set W=%TEMP%\demo-gh-dash
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
(
echo prSections:
echo   - title: Open pull requests
echo     filters: repo:mikecole/chocolatey-packages is:open
echo issuesSections:
echo   - title: Issues
echo     filters: repo:mikecole/chocolatey-packages is:open
)>dash.yml
mode con: cols=116 lines=30
gh-dash --debug --config dash.yml
pause >nul
