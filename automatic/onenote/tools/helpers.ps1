# OneNote on its own is the product OneNoteFreeRetail of Office
function Test-FreeOneNote {
  $config = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' -ErrorAction SilentlyContinue
  return ($config -and ($config.ProductReleaseIds -split ',') -contains 'OneNoteFreeRetail')
}

function Test-OneNote {
  foreach ($key in 'HKLM:\SOFTWARE\Microsoft', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft') {
    $app = Get-ItemProperty "$key\Windows\CurrentVersion\App Paths\OneNote.exe" -ErrorAction SilentlyContinue
    if ($app -and $app.'(default)' -and (Test-Path -LiteralPath $app.'(default)'.Trim('"'))) { return $true }
  }
  return $false
}

function Invoke-DeploymentTool($folder, $configuration) {
  $file = Join-Path $folder 'onenote.xml'
  Set-Content -Path $file -Value $configuration -Encoding UTF8
  Write-Host 'This can take a few minutes'
  Start-ChocolateyProcessAsAdmin -ExeToRun (Join-Path $folder 'setup.exe') -Statements "/configure `"$file`"" -ValidExitCodes @(0, 3010) | Out-Null
}
