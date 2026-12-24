function Get-ZocKey { Get-UninstallRegistryKey -SoftwareName 'ZOC*' -WarningAction SilentlyContinue | Where-Object { $_.Publisher -like 'EmTec*' } }

# The setup asks what to do when ZOC is open, and closing it here would end the user's connections
function Assert-ZocClosed {
  if (Get-Process zoc -ErrorAction SilentlyContinue) { throw 'ZOC is open. Close it and try again.' }
}
