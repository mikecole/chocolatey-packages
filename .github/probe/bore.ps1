Set-Content index.html 'through the tunnel'
$w = Start-Process python -ArgumentList '-m','http.server','8000','--bind','127.0.0.1' -PassThru -WindowStyle Hidden
Run 'version' { bore --version }
$p = Background bore @('server','--secret','abc','--min-port','9000','--max-port','9000')
Start-Sleep 3
$q = Background bore @('local','8000','--to','localhost','--secret','abc')
Start-Sleep 4
Check 'page through tunnel' { (curl.exe -s http://localhost:9000/index.html) -match 'through the tunnel' }
Run 'wrong secret' { cmd /c "bore local 8000 --to localhost --secret wrong 2>&1" }
