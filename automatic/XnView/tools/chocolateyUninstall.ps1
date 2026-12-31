$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

# The exact name, because XnView MP is a different program
$keys = @(Get-UninstallRegistryKey -SoftwareName 'XnView' | Where-Object { $_.PSChildName -eq 'XnView_is1' })

if ($keys.Count -eq 0) {
  Write-Warning 'XnView has already been uninstalled by other means.'
}
foreach ($key in $keys) {
  $packageArgs = @{
    packageName    = 'XnView'
    fileType       = 'exe'
    file           = $key.UninstallString.Trim('"')
    silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    validExitCodes = @(0)
  }
  Close-XnView
  Uninstall-ChocolateyPackage @packageArgs
}

# The uninstaller leaves its file types behind, pointing to the program that is gone. Another copy keeps its own.
if ($keys.Count -and $keys[0].InstallLocation) {
  $program = Join-Path $keys[0].InstallLocation 'xnview.exe'
  $classes = 'HKLM:\Software\Classes'
  $types = @(Get-Item -Path "$classes\XnView.*", "$classes\Applications\xnview.exe" -ErrorAction SilentlyContinue)
  foreach ($type in $types) {
    $commands = @(Get-ChildItem -LiteralPath "$($type.PSPath)\shell" -Recurse -ErrorAction SilentlyContinue |
      Where-Object { $_.PSChildName -eq 'command' } | ForEach-Object { [string] $_.GetValue('') })
    $others = @($commands | Where-Object { $_.IndexOf($program, [StringComparison]::OrdinalIgnoreCase) -lt 0 })
    if ($commands -and -not $others -and -not (Test-Path -LiteralPath $program)) { Remove-Item -LiteralPath $type.PSPath -Recurse -Force }
  }
}
