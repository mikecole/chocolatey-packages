@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title kubeshark
set W=%TEMP%\demo-kubeshark
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
kubeshark version
kubeshark tap --help
pause >nul
