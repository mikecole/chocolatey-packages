@echo off
cd /d %TEMP%
set "PATH=C:\ProgramData\chocolatey\lib\w64devkit\tools\w64devkit\bin;%PATH%"
(echo #include ^<stdio.h^>& echo int main^(void^) { puts^("Hello from w64devkit"^); return 0; }) > hello.c
prompt $G$S
echo on
gcc --version
gcc hello.c -o hello.exe
hello.exe
make --version
@cmd /k
