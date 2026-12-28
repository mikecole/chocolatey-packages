@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title fq
set W=%TEMP%\demo-fq
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
copy /y "%~dp0..\..\icons\8bitdoultimatesoftware.png" picture.png >nul
fq --version
fq -d png "{width:.chunks[0].width,height:.chunks[0].height,parts:(.chunks|length)}" picture.png
fq ".chunks[0]" picture.png
fq -r ".chunks[].type" picture.png
pause >nul
