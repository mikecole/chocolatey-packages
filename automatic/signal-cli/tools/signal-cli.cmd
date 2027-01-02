@echo off
setlocal
rem signal-cli needs Java 25, and JAVA_HOME or the PATH can have an older one
for /d %%D in ("%ProgramFiles%\Eclipse Adoptium\jre-25*") do set "JAVA_HOME=%%D"
"%~dp0signal-cli\bin\signal-cli.bat" %*
