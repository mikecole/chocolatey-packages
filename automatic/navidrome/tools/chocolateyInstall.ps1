$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'navidrome'
  fileType       = 'msi'
  url            = 'https://github.com/navidrome/navidrome/releases/download/v0.66.0/navidrome_0.66.0_windows_386_installer.msi'
  checksum       = '15e814e9d908c1e9863c8f1635cbefa51ab23d8c26956541df65bfa92c272e4a'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/navidrome/navidrome/releases/download/v0.66.0/navidrome_0.66.0_windows_amd64_installer.msi'
  checksum64     = '93f32fc7d3ff2de447a10d81ae64f1062e5233bbbaf23532f3a6f2cfa9ceb269'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\navidrome.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Navidrome*'
}

# The installer writes these settings to navidrome.ini again. Pass on the current ones, so that changes in that file are kept
$folder = if ((Get-OSArchitectureWidth) -eq 64 -and $env:ChocolateyForceX86) { ${env:ProgramFiles(x86)} } else { $env:ProgramFiles }
$ini = Join-Path $folder 'Navidrome\navidrome.ini'
if (Test-Path -LiteralPath $ini) {
  $settings = [ordered] @{ Port = 'ND_PORT'; MusicFolder = 'ND_MUSICFOLDER'; DataFolder = 'ND_DATAFOLDER' }
  $lines = Get-Content -LiteralPath $ini
  foreach ($name in $settings.Keys) {
    $property = $settings[$name]
    $value = $lines | Where-Object { $_ -match "^\s*$name\s*=" } | Select-Object -Last 1
    if ($value -match "=\s*(['`"]?)(.+?)\1\s*$" -and "$env:ChocolateyInstallArguments" -notmatch $property) {
      $packageArgs.silentArgs += " $property=`"$($Matches[2].Trim())`""
    }
  }
}

Install-ChocolateyPackage @packageArgs
