@echo off
chcp 65001 >nul
mode con: cols=118 lines=42
title pdfcpu
set W=%TEMP%\demo-pdfcpu
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
copy /y "%~dp0..\..\icons\mayo.png" . >nul
copy /y "%~dp0..\..\icons\actual-budget.png" . >nul
pdfcpu version
pdfcpu import one.pdf mayo.png
pdfcpu import two.pdf actual-budget.png
pdfcpu merge all.pdf one.pdf two.pdf
pdfcpu validate all.pdf
pdfcpu info all.pdf
pause >nul
