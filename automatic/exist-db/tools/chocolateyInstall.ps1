$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

Assert-NotRunning 'install'

$unzipDir = Join-Path $toolsDir 'unzipped'
$packageArgs = @{
  packageName    = 'exist-db'
  unzipLocation  = $unzipDir
  url64bit       = 'https://github.com/eXist-db/exist/releases/download/eXist-6.4.2/exist-distribution-6.4.2-win.zip'
  checksum64     = '634bc69a5ee0a642d76a6ad4fad34554e6cdf0f211fc0c8e8217db2b06b99426'
  checksumType64 = 'sha256'
}

try {
  Install-ChocolateyZipPackage @packageArgs

  # Everything is in one folder, named after the version
  $source = @(Get-ChildItem $unzipDir -Directory -Filter 'exist-distribution-*')[0].FullName
  if (-not $source -or -not (Test-Path (Join-Path $source 'bin\launcher.bat'))) { throw 'bin\launcher.bat not found in the zip' }

  $before = Get-Installed
  $after = @{}
  foreach ($file in Get-ChildItem $source -Recurse -File) {
    $path = $file.FullName.Substring($source.Length + 1)
    $target = Join-Path $appDir $path
    $after[$path] = Get-Hash $file.FullName

    # A configuration file the user has changed: keep it, and put the new one beside it
    if ($path -like 'etc\*' -and (Test-Path -LiteralPath $target)) {
      $current = Get-Hash $target
      if ($current -ne $after[$path] -and $current -ne $before[$path]) {
        # Same new file as last time (a reinstall): the user already has it
        if ($before[$path] -ne $after[$path]) {
          Copy-Item -LiteralPath $file.FullName -Destination "$target.new" -Force
          Write-Warning "Kept your changed $target. The new version's is $path.new; compare the two."
        }
        continue
      }
    }

    New-Item (Split-Path -Parent $target) -ItemType Directory -Force | Out-Null
    Copy-Item -LiteralPath $file.FullName -Destination $target -Force
  }

  # Remove the previous version's files that this one no longer has, such as older libraries
  foreach ($path in $before.Keys) {
    $target = Join-Path $appDir $path
    if (-not $after.ContainsKey($path) -and (Test-Path -LiteralPath $target) -and (Get-Hash $target) -eq $before[$path]) {
      Remove-Item -LiteralPath $target -Force
    }
  }

  $after.Keys | Sort-Object | ForEach-Object { "$($after[$_]) $_" } | Set-Content $manifest -Encoding UTF8
} finally {
  if (Test-Path $unzipDir) { Remove-Item $unzipDir -Recurse -Force }
}

# Let the Users group (S-1-5-32-545) write here, whatever the tools location's own permissions are
& "$env:SystemRoot\System32\icacls.exe" $appDir /grant '*S-1-5-32-545:(OI)(CI)M' /Q | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not give users write access to $appDir (icacls exit code $LASTEXITCODE)" }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'eXist-db Launcher.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath (Join-Path $appDir 'bin\launcher.bat') `
  -WorkingDirectory $appDir -IconLocation (Join-Path $appDir 'etc\webapp\resources\exist_icon_16x16.ico')

Write-Host "eXist-db is in $appDir"
if (-not (Get-Command 'java.exe' -ErrorAction SilentlyContinue)) {
  Write-Warning 'eXist-db needs Java 8 or later, and there is no java.exe on the PATH. For example: choco install temurin8'
}
