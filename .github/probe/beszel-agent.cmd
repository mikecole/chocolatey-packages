@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title beszel-agent
set W=%TEMP%\demo-beszel-agent
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
ssh-keygen -q -t ed25519 -N "" -f key <nul
set /p KEY=<key.pub
beszel-agent -version
start "" /b beszel-agent -key "%KEY%"
ping -n 5 127.0.0.1 >nul
beszel-agent health
pause >nul
