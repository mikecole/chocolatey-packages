cmd /c "go mod init example.com/demo 2>&1"
Copy-Item "$PSScriptRoot\main.go.txt" main.go
Run 'version' { gosec -version }
Run 'scan' { cmd /c "gosec ./... 2>&1" }
Run 'exclude' { cmd /c "gosec -quiet -exclude=G401,G501 ./... 2>&1" }
Run 'html report' { cmd /c "gosec -quiet -no-fail -fmt=html -out=results.html ./... 2>&1" }
Check 'report written' { (Get-Item results.html).Length -gt 1000 }
Run 'go' { go version }
