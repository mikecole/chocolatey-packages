New-Item 'HKCU:\Software\SASM Project\SASM' -Force | Out-Null
Set-ItemProperty 'HKCU:\Software\SASM Project\SASM' language 1 -Type DWord
Start-Process "$env:ChocolateyInstall\lib\sasm\tools\SASM\sasm.exe"
