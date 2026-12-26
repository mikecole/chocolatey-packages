$ErrorActionPreference = 'Stop'

# Version 2.14.1 of this package put its own folder in the PATH. getopt now has a shim instead.
$old = Join-Path (Split-Path -Parent $PSScriptRoot) 'binaries'
$path = Get-EnvironmentVariable -Name 'Path' -Scope 'Machine' -PreserveVariables
$parts = $path -split ';'
if ($parts -contains $old) {
  Set-EnvironmentVariable -Name 'Path' -Value (($parts | Where-Object { $_ -ne $old }) -join ';') -Scope 'Machine'
}
if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Recurse -Force }
