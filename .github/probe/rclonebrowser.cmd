@echo off
rclone config create repository alias remote="%GITHUB_WORKSPACE%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0rb-demo.ps1" > "%TEMP%\rb-demo.txt" 2>&1
