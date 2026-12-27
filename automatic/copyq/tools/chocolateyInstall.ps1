$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'CopyQ is only available for 64-bit Windows.' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$pp = Get-PackageParameters
if ($pp.ToggleShortcut) { Write-Warning 'The ToggleShortcut parameter is gone. Set the shortcut in CopyQ under File > Preferences > Shortcuts.' }

# An upgrade keeps the scope and the options of the installed version
$scope = '/ALLUSERS'
$tasks = 'startup', 'desktopicon'
$installed = Get-UninstallRegistryKey -SoftwareName 'CopyQ*' | Where-Object { $_.PSChildName -like '{9DF1F443-*_is1' } | Select-Object -First 1
if ($installed) {
  if ($installed.PSPath -match 'HKEY_CURRENT_USER') { $scope = '/CURRENTUSER' }
  $tasks = "$($installed.'Inno Setup: Selected Tasks')" -split ',' | Where-Object { $_ }
}
if ($pp.NoStartup) { $tasks = $tasks | Where-Object { $_ -ne 'startup' } }
if ($pp.NoDesktopIcon) { $tasks = $tasks | Where-Object { $_ -ne 'desktopicon' } }

$packageArgs = @{
  packageName    = 'copyq'
  fileFullPath   = "$env:TEMP\copyq\$env:ChocolateyPackageVersion\copyqInstall.exe"
  url64bit       = 'https://github.com/hluk/CopyQ/releases/download/v17.0.0/copyq-17.0.0-setup.exe'
  checksum64     = '33585174067273b391df13c0332adb60a3797ec47bfff9c26ff7c26e7dcd85d8'
  checksumType64 = 'sha256'
}
$installer = Get-ChocolateyWebFile @packageArgs

if ($installed) { Stop-CopyQ (Split-Path -Parent $installed.UninstallString.Trim('"')) }

# The 64-bit installer doesn't see a 32-bit CopyQ, and would leave both installed
if ($installed.PSPath -match 'WOW6432Node') {
  Write-Host "Removing the 32-bit $($installed.DisplayName) first"
  $uninstallArgs = @{
    PackageName    = 'copyq'
    FileType       = 'exe'
    SilentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    File           = $installed.UninstallString.Trim('"')
    ValidExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @uninstallArgs
}

$silentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART $scope /TASKS=`"$($tasks -join ',')`""
Install-ChocolateyInstallPackage -PackageName 'copyq' -FileType 'exe' -SilentArgs $silentArgs -File $installer -ValidExitCodes @(0)

# So that "copyq" works in the Run window
$key = Get-UninstallRegistryKey -SoftwareName 'CopyQ*' | Where-Object { $_.PSChildName -like '{9DF1F443-*_is1' } | Select-Object -First 1
$exe = Join-Path (Split-Path -Parent $key.UninstallString.Trim('"')) 'copyq.exe'
New-Item $appPath -Force | Out-Null
Set-Item $appPath $exe
