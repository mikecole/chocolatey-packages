@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title easytier
set W=%TEMP%\demo-easytier
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
start "" /b easytier-core --no-tun --network-name home --network-secret test -i 10.1.1.1 >core.log 2>&1
ping -n 6 127.0.0.1 >nul
easytier-core --version
easytier-cli node
easytier-cli peer
pause >nul
