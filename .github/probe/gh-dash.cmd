@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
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
gh-dash --config dash.yml
pause >nul
