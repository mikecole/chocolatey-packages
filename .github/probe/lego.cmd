@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title lego
set W=%TEMP%\demo-lego
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
lego --version
lego run --help
pause >nul
