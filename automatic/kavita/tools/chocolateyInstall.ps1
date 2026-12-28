$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path (Get-ToolsLocation) 'Kavita'

$packageArgs = @{
  packageName    = 'kavita'
  fileFullPath   = Join-Path $tools 'kavita.tar.gz'
  url            = 'https://github.com/Kareadita/Kavita/releases/download/v0.9.2/kavita-win-x86.tar.gz'
  checksum       = '7b6bea15cf50493ba0d6e9177eb94a1c99662fdb5fc6d30d14ef6b9490a791c7'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/Kareadita/Kavita/releases/download/v0.9.2/kavita-win-x64.tar.gz'
  checksum64     = 'a8eb3cc90d6ebc454c7e3e0e4a37f3e97358e28f7241604fb5ab3e53893d2d7b'
  checksumType64 = 'sha256'
}

$unpacked = Join-Path $tools 'unpacked'
if (Test-Path -LiteralPath $unpacked) { Remove-Item -LiteralPath $unpacked -Recurse -Force }

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $unpacked -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $unpacked -PackageName $packageArgs.packageName
$program = Join-Path $unpacked 'Kavita'
if (-not (Test-Path -LiteralPath (Join-Path $program 'Kavita.exe'))) { throw 'The download has unexpected contents' }

# Kavita keeps its database in the folder "config" next to the program, so install it outside of the
# package folder, and never touch that folder
$items = @(Get-ChildItem -LiteralPath $program -Force | Where-Object { $_.Name -ne 'config' })
New-Item -ItemType Directory -Path $folder -Force | Out-Null

# Remove the files of the previous version, because some have the version number in their name
$list = Join-Path $folder 'chocolatey-files.txt'
if (Test-Path -LiteralPath $list) {
  foreach ($name in Get-Content -LiteralPath $list -Encoding UTF8) {
    $target = Join-Path $folder $name
    if ($name -and $name -ne 'config' -and (Test-Path -LiteralPath $target)) { Remove-Item -LiteralPath $target -Recurse -Force }
  }
}
foreach ($item in $items) {
  $target = Join-Path $folder $item.Name
  if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
  Move-Item -LiteralPath $item.FullName -Destination $target
}
Remove-Item -LiteralPath $unpacked -Recurse -Force

# For the next version and the uninstall script
Set-Content -LiteralPath $list -Value $items.Name -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tools 'installed.txt') -Value (@($folder) + $items.Name) -Encoding UTF8

# It only finds its files when it starts in its own folder
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Kavita.lnk" -TargetPath (Join-Path $folder 'Kavita.exe') -WorkingDirectory $folder
