@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title gitoxide
set W=%TEMP%\demo-gitoxide
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
gix clone --depth 20 https://github.com/mikecole/chocolatey-packages demo >nul 2>&1
cd demo
echo hello>new-file.txt
echo change>>README.md
gix --version
gix status
gix log -n 5
gix tag list
pause >nul
