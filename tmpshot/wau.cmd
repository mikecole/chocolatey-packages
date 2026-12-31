@echo off
cls
title Winget-AutoUpdate
reg query HKLM\SOFTWARE\Romanitho\Winget-AutoUpdate
schtasks /query /tn WAU\
where winget
pause >nul
