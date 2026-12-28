@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title gosec
set W=%TEMP%\demo-gosec
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
go mod init example.com/demo >nul 2>&1
copy /y "%~dp0main.go.txt" main.go >nul
gosec -quiet ./...
pause >nul
