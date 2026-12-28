New-Item share -ItemType Directory | Out-Null; Set-Content share\a.txt 'shared file'
Run 'version' { miniserve --version }
$p = Background miniserve @('-i','127.0.0.1','-p','3000','--auth','joe:secret','share')
Start-Sleep 3
Run 'without password' { curl.exe -s -o NUL -w '%{http_code}' http://127.0.0.1:3000/ }
Check 'file with password' { (curl.exe -s -u joe:secret http://127.0.0.1:3000/a.txt) -match 'shared file' }
$q = Background miniserve @('--upload-files','-p','3001','share')
Start-Sleep 3
Set-Content up.txt 'uploaded'
Run 'upload' { curl.exe -s -o NUL -w '%{http_code}' -F 'path=@up.txt' 'http://127.0.0.1:3001/upload?path=/' }
Check 'uploaded' { Test-Path share\up.txt }
Get-NetTCPConnection -State Listen -LocalPort 3000, 3001 | Format-Table LocalAddress, LocalPort | Out-String | Write-Host
