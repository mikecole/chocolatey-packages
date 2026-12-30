$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path $tools 'Win11Debloat'
$unpacked = Join-Path $tools 'unpacked'

$packageArgs = @{
  packageName  = 'win11debloat'
  fileFullPath = Join-Path $tools 'win11debloat.zip'
  url          = 'https://github.com/Raphire/Win11Debloat/releases/download/2026.12.28-r2/Win11Debloat.zip'
  checksum     = '6cac2552e22e577679bdd418e7cfef5bcff8f67d2422fc67f48e27cf1ee582fb'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force

# The download's folder is named after the version
$new = @(Get-ChildItem -LiteralPath $unpacked -Directory)
if ($new.Count -ne 1 -or -not (Test-Path -LiteralPath (Join-Path $new[0].FullName 'Win11Debloat.ps1'))) { throw 'The download has unexpected contents' }
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
Move-Item -LiteralPath $new[0].FullName -Destination $folder
Remove-Item -LiteralPath $unpacked -Recurse -Force

Install-BinFile -Name 'win11debloat' -Path (Join-Path $tools 'win11debloat.cmd')

# The shortcut must not start in the app's folder, which would keep it from being removed while Win11Debloat is open
$script = Join-Path $folder 'Win11Debloat.ps1'
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Win11Debloat.lnk" `
  -TargetPath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" `
  -Arguments "-NoProfile -ExecutionPolicy Bypass -File `"$script`"" -WorkingDirectory "$env:SystemRoot\System32" -RunAsAdmin
