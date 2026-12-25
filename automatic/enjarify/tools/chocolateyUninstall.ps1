$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'enjarify' -Path (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'enjarify.cmd')
