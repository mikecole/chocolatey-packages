@echo off
cd /d %TEMP%
(echo package main& echo.& echo import "fmt"& echo.& echo // greet says hello& echo func greet^(name string^) string {& echo     return fmt.Sprintf^("Hello, %%s!", name^)& echo }& echo.& echo func main^(^) {& echo     fmt.Println^(greet^("Chocolatey"^)^)& echo }) > hello.go
prompt $G$S
echo on
chroma --version
chroma --formatter terminal256 --style monokai hello.go
@cmd /k
