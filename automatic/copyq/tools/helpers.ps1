$appPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\copyq.exe'

# CopyQ runs in the background, and keeps its files in use
function Stop-CopyQ($Folder) {
  $exe = Join-Path $Folder 'copyq.exe'
  $running = { Get-Process copyq -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe } }
  if (-not (& $running)) { return }

  Write-Host 'Closing CopyQ'
  Start-Process $exe -ArgumentList 'exit' -WindowStyle Hidden
  for ($i = 0; $i -lt 20 -and (& $running); $i++) { Start-Sleep -Milliseconds 500 }
  & $running | Stop-Process -Force -ErrorAction SilentlyContinue
}

function Uninstall-CopyQ($Key) {
  $uninstaller = $Key.UninstallString.Trim('"')
  Stop-CopyQ (Split-Path -Parent $uninstaller)
  $uninstallArgs = @{
    PackageName    = 'copyq'
    FileType       = 'exe'
    SilentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    File           = $uninstaller
    ValidExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @uninstallArgs
}
