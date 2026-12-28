@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title presenterm
set W=%TEMP%\demo-presenterm
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
copy /y "%~dp0slides.md" . >nul
presenterm slides.md
pause >nul
