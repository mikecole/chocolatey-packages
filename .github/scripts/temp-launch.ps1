$env:PATH = [Environment]::GetEnvironmentVariable('PATH', 'Machine')
$d = New-Item "$env:TEMP\hello" -ItemType Directory -Force
Set-Content "$d\hello.c" "#include <stdio.h>`nint main(void) { puts(`"Hello from a program made with llvm-mingw`"); return 0; }"
Start-Process cmd.exe '/k mode con cols=110 lines=30 & x86_64-w64-mingw32-clang --version & x86_64-w64-mingw32-clang hello.c -o hello.exe & hello.exe & aarch64-w64-mingw32-clang hello.c -o hello-arm64.exe & dir /b' -WorkingDirectory $d
