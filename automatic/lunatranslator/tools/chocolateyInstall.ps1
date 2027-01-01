$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has LunaTranslator for 64-bit Windows only.' }

# LunaTranslator saves its settings next to the program, so it needs a folder that users can write to
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path (Get-ToolsLocation) 'LunaTranslator'
$program = Join-Path $folder 'LunaTranslator.exe'
$unpacked = Join-Path $tools 'unpacked'
Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8

$packageArgs = @{
  packageName    = 'lunatranslator'
  url64bit       = 'https://github.com/HIllya51/LunaTranslator/releases/download/v12.1.4.14/LunaTranslator_x64.zip'
  checksum64     = 'bfdf5d7475f5b71a788f3aa1b85fadb6794477366fbbbb346f4bccca1b327fc9'
  checksumType64 = 'sha256'
  unzipLocation  = $unpacked
}

# It updates itself, so it can be newer than this package
$installed = if (Test-Path -LiteralPath $program) { (Get-Item -LiteralPath $program).VersionInfo.FileVersion }
if ($installed -match '^\d+(\.\d+)+$' -and [version] $installed -gt [version] '12.1.4.14' -and -not $env:ChocolateyForce) {
  Write-Host "LunaTranslator $installed is already installed."
} else {
  Install-ChocolateyZipPackage @packageArgs
  $new = Join-Path $unpacked 'LunaTranslator_x64'
  if (-not (Test-Path -LiteralPath (Join-Path $new 'LunaTranslator.exe'))) { throw 'The download has unexpected contents' }

  # Close a running LunaTranslator, which keeps its files in use
  $running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing LunaTranslator.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }

  # Replace the files of the previous version, but not the user's settings
  New-Item -ItemType Directory -Path $folder -Force | Out-Null
  foreach ($item in Get-ChildItem -LiteralPath $new -Force) {
    $old = Join-Path $folder $item.Name
    if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Recurse -Force }
    Copy-Item -LiteralPath $item.FullName -Destination $folder -Recurse -Force
  }
  Remove-Item -LiteralPath $unpacked -Recurse -Force
}

$programs = [Environment]::GetFolderPath('CommonPrograms')
Install-ChocolateyShortcut -ShortcutFilePath "$programs\LunaTranslator.lnk" -TargetPath $program -WorkingDirectory $folder
Install-ChocolateyShortcut -ShortcutFilePath "$programs\LunaTranslator (Admin).lnk" -TargetPath (Join-Path $folder 'LunaTranslator_admin.exe') -WorkingDirectory $folder
