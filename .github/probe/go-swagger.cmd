@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title go-swagger
set W=%TEMP%\demo-go-swagger
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
swagger version
swagger init spec --title "Pet shop" --version 1.0.0 --format json
swagger validate swagger.json
swagger generate --help
pause >nul
