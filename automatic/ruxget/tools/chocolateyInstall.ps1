$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

$packageArgs = @{
  packageName    = 'ruxget'
  fileType       = 'exe'
  url            = 'https://hidaydream.cloud/download/Ruxget-0.4.115-Windows-Setup.exe'
  checksum       = '72f520ff4abeeed32c749592661cc3eb5fc0845e82c0630318185a46a16967f9'
  checksumType   = 'sha256'
  # The setup's quiet mode, which Ruxget uses to update itself. The number is a process to wait for: 0 is none.
  silentArgs     = '--update 0'
  validExitCodes = @(0)
  softwareName   = 'Ruxget'
}

Stop-Ruxget
Install-ChocolateyPackage @packageArgs

$exe = Join-Path $ruxgetFolder 'Ruxget.exe'
$installed = (Get-ItemProperty $ruxgetKey -ErrorAction SilentlyContinue).DisplayVersion
if (-not (Test-Path -LiteralPath $exe) -or -not $installed) { throw "The setup ended, but Ruxget is not in $ruxgetFolder" }

# The quiet mode adds no shortcuts
Install-ChocolateyShortcut -ShortcutFilePath $ruxgetShortcut -TargetPath $exe -WorkingDirectory $ruxgetFolder
