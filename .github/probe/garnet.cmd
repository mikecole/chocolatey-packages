@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title garnet
set W=%TEMP%\demo-garnet
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
GarnetServer --bind 127.0.0.1
pause >nul
