@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title genact
set W=%TEMP%\demo-genact
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
genact -m cargo -m download -i 25 --exit-after-time 60s
pause >nul
