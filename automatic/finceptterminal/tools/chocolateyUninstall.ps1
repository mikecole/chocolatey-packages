$ErrorActionPreference = 'Stop'

& (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'uninstall.ps1')
