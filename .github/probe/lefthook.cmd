@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title lefthook
set W=%TEMP%\demo-lefthook
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
git init -q -b main shop
cd shop
git config user.name Test
git config user.email test@example.com
copy /y "%~dp0lefthook.yml" . >nul
lefthook version
lefthook install
git add lefthook.yml
git commit -m "First commit"
pause >nul
