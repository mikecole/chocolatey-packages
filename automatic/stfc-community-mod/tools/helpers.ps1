# The game folder of the last install, so that upgrades and the uninstall find a custom one
$registryKey = 'HKLM:\SOFTWARE\stfc-community-mod'

function Get-RememberedFolder {
  (Get-ItemProperty -Path $registryKey -Name GameFolder -ErrorAction SilentlyContinue).GameFolder
}

function Set-RememberedFolder([string] $Folder) {
  if (-not (Test-Path $registryKey)) { New-Item $registryKey -Force | Out-Null }
  Set-ItemProperty -Path $registryKey -Name GameFolder -Value $Folder
}

# Many programs have a version.dll, so go by the product name
function Test-ModFile([string] $File) {
  (Test-Path -LiteralPath $File) -and (Get-Item -LiteralPath $File).VersionInfo.ProductName -eq 'STFC: Community Mod'
}

function Get-ModVersion([string] $File) {
  $info = (Get-Item -LiteralPath $File).VersionInfo
  [version] "$($info.FileMajorPart).$($info.FileMinorPart).$($info.FileBuildPart).$($info.FilePrivatePart)"
}

# The game locks the file while it runs
function Assert-GameClosed([string] $Folder) {
  $program = Join-Path $Folder 'prime.exe'
  $running = Get-Process prime -ErrorAction SilentlyContinue | Where-Object { -not $_.Path -or $_.Path -eq $program }
  if ($running) { throw 'Star Trek Fleet Command is running. Close the game and try again.' }
}
