@echo off
cd /d %USERPROFILE%
grok --version
start "" /min powershell -NoProfile -Command "1..60 | ForEach-Object { Start-Sleep 1; Stop-Process -Name msedge -Force -ErrorAction SilentlyContinue }"
grok
pause
