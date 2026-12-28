@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title aichat
set W=%TEMP%\demo-aichat
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
set AICHAT_CONFIG_DIR=%CD%\cfg
mkdir cfg
copy /y "%~dp0aichat.yaml" cfg\config.yaml >nul
start "" /b python "%~dp0fakeai.py"
ping -n 3 127.0.0.1 >nul
aichat --version
aichat "What is a symbolic link?"
aichat
pause >nul
