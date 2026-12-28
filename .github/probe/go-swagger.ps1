Run 'version' { swagger version }
curl.exe -s -o pet.json https://petstore.swagger.io/v2/swagger.json
Run 'validate' { swagger validate pet.json }
(Get-Content pet.json -Raw) -replace '"/pet/findByTags"', '"/pet/byTags"' | Set-Content new.json -Encoding ascii
Run 'diff' { swagger diff pet.json new.json }
Run 'init go module' { cmd /c "go mod init example.com/pets 2>&1" }
Run 'generate client' { cmd /c "swagger generate client -f pet.json 2>&1" | Select-Object -Last 5 }
Check 'client written' { Test-Path client\pet\pet_client.go }
$p = Background swagger @('serve','--no-open','-p','8765','pet.json')
Start-Sleep 5
Run 'serve' { curl.exe -s -o NUL -w '%{http_code}' http://127.0.0.1:8765/swagger.json }
