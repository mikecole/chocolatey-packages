Run 'version' { gh-dash --version }
Run 'help' { gh-dash --help }
Run 'gh' { gh --version }
Get-ChildItem "$env:TEMP\demo-gh-dash", $env:TEMP -Filter debug.log -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "LOG $_"; Get-Content $_.FullName -Tail 60 | ForEach-Object { $_.Substring(0, [Math]::Min(500, $_.Length)) } | Write-Host }

