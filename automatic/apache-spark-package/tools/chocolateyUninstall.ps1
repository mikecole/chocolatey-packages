$ErrorActionPreference = 'Stop'
$sparkHome = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'spark'
$bin = Join-Path $sparkHome 'bin'

# Only remove the variable when it still points at this package
if ((Get-EnvironmentVariable -Name 'SPARK_HOME' -Scope Machine) -eq $sparkHome) {
  Uninstall-ChocolateyEnvironmentVariable -VariableName 'SPARK_HOME' -VariableType Machine
}

$path = Get-EnvironmentVariable -Name 'PATH' -Scope Machine -PreserveVariables
$kept = @($path -split ';' | Where-Object { $_.TrimEnd('\') -ne $bin }) -join ';'
if ($kept -ne $path) { Set-EnvironmentVariable -Name 'PATH' -Value $kept -Scope Machine }
