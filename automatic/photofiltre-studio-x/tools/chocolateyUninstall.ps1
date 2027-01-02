$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'PhotoFiltre Studio X*'
if ($keys.Count -eq 0) {
  Write-Warning 'PhotoFiltre Studio X is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
Stop-PhotoFiltre

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself
Uninstall-ChocolateyPackage -PackageName 'photofiltre-studio-x' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The PhotoFiltre Studio X uninstaller did not finish: $uninstaller is still there" }

# The program registers its own file types when it starts, and the uninstaller leaves them behind.
# Other PhotoFiltre versions can use the same names, so only remove those that open this program.
$classes = 'HKLM:\SOFTWARE\Classes'
foreach ($name in 'Pfi', 'Pfs', 'Pfv') {
  $type = "$classes\PhotoFiltre.$name"
  $command = (Get-ItemProperty "$type\shell\open\command" -ErrorAction SilentlyContinue).'(default)'
  if ($command -notlike '*\pfstudiox.exe*') { continue }
  Remove-Item $type -Recurse -Force

  $extension = "$classes\.$($name.ToLower())"
  if ((Get-ItemProperty $extension -ErrorAction SilentlyContinue).'(default)' -ne "PhotoFiltre.$name") { continue }
  $key = Get-Item $extension
  if ($key.SubKeyCount -eq 0 -and $key.ValueCount -eq 1) { Remove-Item $extension -Force } else { Set-ItemProperty $extension -Name '(default)' -Value '' }
}
