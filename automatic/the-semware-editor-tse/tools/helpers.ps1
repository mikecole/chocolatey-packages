$tseFolder = Join-Path $env:USERPROFILE 'TSEPro'
$tseList = Join-Path $tseFolder 'chocolatey-files.txt'
$tseShortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'TSE Pro.lnk'

function Assert-TseClosed {
  $open = Get-Process g32, e32 -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$tseFolder\*" }
  if ($open) { throw 'TSE is open. Close it and try again.' }
}

# Paths of all files in the TSE folder, relative to it
function Get-TseFiles {
  if (Test-Path -LiteralPath $tseFolder) {
    Get-ChildItem -LiteralPath $tseFolder -Recurse -Force -File | ForEach-Object { $_.FullName.Substring($tseFolder.Length + 1) }
  }
}

# The files that this package installed: relative path -> SHA256 right after the install
function Read-TseList {
  $list = @{}
  if (Test-Path -LiteralPath $tseList) {
    foreach ($line in Get-Content -LiteralPath $tseList -Encoding UTF8) {
      $hash, $path = $line -split ' ', 2
      if ($path) { $list[$path] = $hash }
    }
  }
  $list
}
