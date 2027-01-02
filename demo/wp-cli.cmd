@echo off
call refreshenv >nul
cd /d %TEMP%
prompt $G$S
echo on
call wp --info
@cmd /k
