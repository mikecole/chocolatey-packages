@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title git-bug
set W=%TEMP%\demo-git-bug
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
git init -q -b main shop
cd shop
git config user.name Test
git config user.email test@example.com
git commit -q --allow-empty -m First
git bug user new -n "Test User" -e test@example.com --non-interactive
git bug add -t "The logo is too small" -m "It can't be read on a phone." --non-interactive
git bug add -t "Login fails with a long password" -m "More than 64 characters don't work." --non-interactive
git bug add -t "Add a dark theme" -m "Please." --non-interactive
git bug termui
pause >nul
