@echo off
cd /d %TEMP%
prompt $G$S
echo on
set JAVA_HOME
call signal-cli --version
call signal-cli listAccounts
@echo exit code %ERRORLEVEL%
@cmd /k
