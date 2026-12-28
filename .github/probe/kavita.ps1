$d = 'C:\tools\Kavita'
$p = Start-Process "$d\Kavita.exe" -WorkingDirectory $d -PassThru
Start-Sleep 25
Run 'web page' { curl.exe -s -o NUL -w '%{http_code}' http://localhost:5000/ }
$body = '{"username":"tester","password":"Passw0rd!x","email":""}'
Set-Content body.json $body -Encoding ascii
Run 'first account' { curl.exe -s -w '%{http_code}' -H 'Content-Type: application/json' -d '@body.json' http://localhost:5000/api/account/register }
Get-ChildItem "$d\config" | Select-Object -ExpandProperty Name | Write-Host
$script:After = {
  $p = Start-Process 'C:\tools\Kavita\Kavita.exe' -WorkingDirectory 'C:\tools\Kavita' -PassThru
  Start-Sleep 25
  Run 'login after reinstall' { curl.exe -s -o NUL -w '%{http_code}' -H 'Content-Type: application/json' -d '@body.json' http://localhost:5000/api/account/login }
}
$script:Final = { Get-ChildItem C:\tools\Kavita | Select-Object -ExpandProperty Name | Write-Host; Check 'only config left' { @(Get-ChildItem C:\tools\Kavita).Name -join ',' -eq 'config' } }
