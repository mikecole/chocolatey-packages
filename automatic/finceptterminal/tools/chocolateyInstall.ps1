$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Fincept Terminal is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'finceptterminal'
  url64bit       = 'https://github.com/Fincept-Corporation/FinceptTerminal/releases/download/v4.5.4/FinceptTerminal-4.5.4-windows-x64-setup.exe'
  checksum64     = 'c288d7553e6c22f9925e18f23ada4f2c1318f787c29257822fa1777ec3f5681b'
  checksumType64 = 'sha256'
}

# The app can update itself, so it can be newer than this package. Windows lists it under this name.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'com.fincept.terminal.community'
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '4.5.4' -and -not $env:ChocolateyForce) {
  Write-Host "Fincept Terminal $installed is already installed."
  return
}

$folder = Join-Path $env:TEMP "finceptterminal\$env:ChocolateyPackageVersion"
New-Item -ItemType Directory -Path $folder -Force | Out-Null
$setup = Get-ChocolateyWebFile @packageArgs -FileFullPath (Join-Path $folder 'setup.exe')

# Without a window, the installer refuses to replace an installed version, so remove that first. This keeps the user's data.
if ($keys.Count -gt 0) { & (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'uninstall.ps1') }

Install-ChocolateyInstallPackage -PackageName 'finceptterminal' -FileType 'exe' -File64 $setup -ValidExitCodes @(0) `
  -SilentArgs 'install --accept-licenses --confirm-command --default-answer'
Remove-Item -LiteralPath $setup -Force -ErrorAction SilentlyContinue
