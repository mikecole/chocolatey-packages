$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Kiro CLI for 64-bit Windows only.' }
if ([int] (Get-CimInstance Win32_OperatingSystem).BuildNumber -lt 22000) { Write-Warning 'Amazon supports Kiro CLI on Windows 11 only. It may not work on this version of Windows.' }

# The installer for all users
$packageArgs = @{
  packageName    = 'kiro-cli'
  fileType       = 'msi'
  url64bit       = 'https://prod.download.cli.kiro.dev/stable/3.14.0/kiro-cli-x86_64-pc-windows-msvc-system.msi'
  checksum64     = '0d9359a77d2f89665850f5472781c5227347c183f7adce490de38ea89e09f4b1'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\kiro-cli.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Kiro CLI (all users)*'
}

# It can update itself if it runs as administrator, and the installer refuses to replace a newer version
$installed = "$((Get-ItemProperty 'HKLM:\SOFTWARE\Kiro\CLI' -ErrorAction SilentlyContinue).ProductVersion)"
# 3.14.0.0 there is 3.14.0 here
$newer = $installed -match '^(\d+\.\d+\.\d+)\.0$' -and [version] $Matches[1] -gt [version] ($env:ChocolateyPackageVersion -replace '-.*')
if ($newer -and (Test-Path "$env:ProgramFiles\Kiro-Cli\kiro-cli.exe")) {
  Write-Host "Kiro CLI $installed is already installed."
} else {
  Install-ChocolateyPackage @packageArgs
}

if (Test-Path "$env:LOCALAPPDATA\Kiro-Cli\kiro-cli.exe") {
  Write-Warning 'Kiro CLI is also installed for your user account only. Uninstall "Kiro CLI" in the Windows settings, and keep "Kiro CLI (all users)".'
}
