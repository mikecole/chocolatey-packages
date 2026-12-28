$env:AICHAT_CONFIG_DIR = "$pwd\cfg"; New-Item cfg -ItemType Directory | Out-Null
Copy-Item "$PSScriptRoot\aichat.yaml" cfg\config.yaml
$w = Start-Process python -ArgumentList "$PSScriptRoot\fakeai.py" -PassThru -WindowStyle Hidden
Start-Sleep 3
Run 'version' { aichat --version }
Run 'info' { aichat --info }
Run 'question' { aichat 'What is a symbolic link?' }
Set-Content note.txt 'text'
Run 'file' { aichat -f note.txt 'Summarize this' }
Remove-Item Env:AICHAT_CONFIG_DIR
Run 'default folder' { cmd /c "aichat --info 2>&1 <nul" }
