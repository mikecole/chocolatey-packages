$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Kavita.lnk" -Force -ErrorAction SilentlyContinue

# Remove only what the package installed. The folder "config" has the accounts and settings.
$folder, $items = Get-Content -LiteralPath (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'installed.txt') -Encoding UTF8
foreach ($item in @($items) + 'chocolatey-files.txt') {
  $target = Join-Path $folder $item
  if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
}
if (Test-Path -LiteralPath $folder) {
  if (Get-ChildItem -LiteralPath $folder -Force) { Write-Warning "Your Kavita accounts and settings are still in $folder." }
  else { Remove-Item -LiteralPath $folder -Force }
}
