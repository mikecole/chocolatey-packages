# Shared by the install and uninstall scripts

# Uninstalls GoodBuddy. This keeps the user's own data and settings.
function Uninstall-GoodBuddy([string] $InstalledKeyPath) {
  $key = Get-ItemProperty -LiteralPath $InstalledKeyPath

  # UninstallString: "C:\...\Uninstall GoodBuddy.exe" /allusers
  if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($key.UninstallString)" }
  $uninstaller = $Matches[1]
  $installDir = Split-Path -Parent $uninstaller

  # The uninstaller copies itself to the temp folder, returns at once and carries on in the background,
  # so wait until it has removed itself. There are about 30,000 files, so that can take a while.
  Uninstall-ChocolateyPackage -PackageName 'goodbuddy' -FileType 'exe' -SilentArgs '/allusers /S' `
    -ValidExitCodes @(0) -File $uninstaller
  for ($i = 0; $i -lt 600 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $InstalledKeyPath)); $i++) { Start-Sleep -Seconds 1 }
  if (Test-Path -LiteralPath $uninstaller) { throw "The GoodBuddy uninstaller did not finish: $uninstaller is still there" }

  if ((Test-Path -LiteralPath $installDir) -and -not (Get-ChildItem -LiteralPath $installDir -Recurse -Force -File)) {
    Remove-Item -LiteralPath $installDir -Recurse -Force
  }
}
