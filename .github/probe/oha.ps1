Set-Content index.html 'hello'
$w = Start-Process python -ArgumentList '-m','http.server','8000','--bind','127.0.0.1' -PassThru -WindowStyle Hidden
Start-Sleep 3
Run 'version' { oha --version }
Run '1000 requests' { oha --no-tui -n 1000 -c 10 http://127.0.0.1:8000/index.html }
Run 'rate' { oha --no-tui -z 3s -q 50 http://127.0.0.1:8000/index.html }
Run 'json' { oha --no-tui --output-format json -n 20 http://127.0.0.1:8000/index.html | Select-Object -First 5 }
$p = Background oha @('--no-tui','-z','300s','-q','5','http://127.0.0.1:8000/')
