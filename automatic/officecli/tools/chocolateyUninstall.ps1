$ErrorActionPreference = 'Stop'

foreach ($name in 'OFFICECLI_SKIP_UPDATE', 'OFFICECLI_NO_AUTO_INSTALL') {
  if ((Get-EnvironmentVariable -Name $name -Scope Machine) -eq '1') {
    Uninstall-ChocolateyEnvironmentVariable -VariableName $name -VariableType Machine
  }
}
