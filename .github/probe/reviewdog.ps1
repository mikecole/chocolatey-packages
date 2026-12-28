Set-Content rd.cmd @'
@echo off
git init -q -b main shop
cd shop
git config user.name Test
git config user.email test@example.com
git config core.autocrlf false
echo package main>main.go
git add . 
git commit -q -m First
echo func Foo() {}>>main.go
echo func Bar() {}>>main.go
(
echo main.go:1:1: an old problem that you didn't touch
echo main.go:2:6: exported function Foo should have a comment
echo main.go:3:6: exported function Bar should have a comment
)>lint.txt
reviewdog -version
type lint.txt
echo.
echo Only the new ones:
type lint.txt | reviewdog -efm="%%f:%%l:%%c: %%m" -diff="git diff main"
'@ -Encoding ascii
Run 'version' { reviewdog -version }
Run 'only new findings' { cmd /c rd.cmd }
Run 'list' { reviewdog -list | Select-Object -First 15 }
