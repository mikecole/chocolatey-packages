@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title miniserve
set W=%TEMP%\demo-miniserve
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
mkdir share
copy /y "%~dp0..\..\icons\*a*.png" share >nul
start "" /b miniserve -i 127.0.0.1 share
ping -n 4 127.0.0.1 >nul
start msedge --no-first-run --window-size=1000,700 --window-position=0,0 --app=http://127.0.0.1:8080
pause >nul
