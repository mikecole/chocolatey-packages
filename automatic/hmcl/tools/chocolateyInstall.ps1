$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# HMCL keeps its settings and games next to the program, so it needs a folder that users can write to
$folder = Join-Path (Get-ToolsLocation) 'HMCL'
$program = Join-Path $folder 'HMCL.exe'

$packageArgs = @{
  packageName  = 'hmcl'
  fileFullPath = Join-Path $tools 'HMCL.exe'
  url          = 'https://github.com/HMCL-dev/HMCL/releases/download/v3.17.3/HMCL-3.17.3.exe'
  checksum     = '1e5141a1bf2385a5300d0229747cbd615c6cc76b10baedb4240caac752adb5a0'
  checksumType = 'sha256'
}

# It updates itself, so it can be newer than this package. The version is in the Java archive after the program,
# which .NET can only open without the program in front of it.
$installed = $null
if (Test-Path -LiteralPath $program) {
  try {
    Add-Type -AssemblyName System.IO.Compression
    $bytes = [IO.File]::ReadAllBytes($program)
    $end = $bytes.Length - 22
    while ($end -gt 0 -and [BitConverter]::ToUInt32($bytes, $end) -ne 0x06054b50) { $end-- }
    $start = $end - [BitConverter]::ToUInt32($bytes, $end + 12) - [BitConverter]::ToUInt32($bytes, $end + 16)
    $zip = New-Object IO.Compression.ZipArchive (New-Object IO.MemoryStream ($bytes, [int] $start, [int] ($bytes.Length - $start)))
    $reader = New-Object IO.StreamReader ($zip.GetEntry('META-INF/MANIFEST.MF').Open())
    if ($reader.ReadToEnd() -match '(?m)^Implementation-Version: *(\d+(\.\d+)+)') { $installed = [version] $Matches[1] }
    $zip.Dispose()
  } catch { Write-Debug "Could not read the version of $program" }
}

if ($installed -and $installed -gt [version] '3.17.3' -and -not $env:ChocolateyForce) {
  Write-Host "HMCL $installed is already installed."
} else {
  Get-ChocolateyWebFile @packageArgs
  New-Item -ItemType Directory -Path $folder -Force | Out-Null

  # Close a running HMCL. It runs in Java, which keeps the program file in use
  $running = @(Get-Process java, javaw, HMCL -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like 'Hello Minecraft! Launcher*' -or $_.Path -eq $program })
  if ($running) {
    Write-Warning 'Closing HMCL.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  Move-Item -LiteralPath $packageArgs.fileFullPath -Destination $program -Force
}

Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Hello Minecraft! Launcher.lnk" -TargetPath $program -WorkingDirectory $folder
