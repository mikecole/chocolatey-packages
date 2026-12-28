@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title oha
set W=%TEMP%\demo-oha
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
echo hello>index.html
start "" /b python -m http.server 8000 --bind 127.0.0.1 >nul 2>&1
ping -n 3 127.0.0.1 >nul
oha --no-tui -n 2000 -c 20 http://127.0.0.1:8000/index.html
pause >nul
