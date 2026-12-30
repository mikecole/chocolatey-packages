# The browsers that Betterfox has a user.js for, and where they keep profiles.ini
$browsers = [ordered] @{
  firefox  = Join-Path $env:APPDATA 'Mozilla\Firefox'
  zen      = Join-Path $env:APPDATA 'zen'
  waterfox = Join-Path $env:APPDATA 'Waterfox'
}

# The last line of an installed user.js. Its checksum shows whether someone has changed the file since.
$marker = '// Installed by the Chocolatey package betterfox. SHA256 of the lines above: '
$utf8 = New-Object System.Text.UTF8Encoding $false

function Get-TextHash([string] $Text) {
  $sha = [Security.Cryptography.SHA256]::Create()
  try { -join ($sha.ComputeHash($utf8.GetBytes($Text)) | ForEach-Object { $_.ToString('x2') }) } finally { $sha.Dispose() }
}

# The current user's profiles of a browser
function Get-BrowserProfile([string] $Browser) {
  $root = $browsers[$Browser]
  $ini = Join-Path $root 'profiles.ini'
  if (-not (Test-Path -LiteralPath $ini)) { return }

  $sections = [ordered] @{}
  $section = $null
  foreach ($line in [IO.File]::ReadAllLines($ini, $utf8)) {
    if ($line -match '^\s*\[(.+)\]\s*$') { $section = $Matches[1]; $sections[$section] = @{} }
    elseif ($section -and $line -match '^\s*([^=;#]+?)\s*=\s*(.*?)\s*$') { $sections[$section][$Matches[1]] = $Matches[2] }
  }

  # Each installed copy of the browser has its own default. Without those, it is the profile marked as default.
  [array] $defaults = $sections.Keys | Where-Object { $_ -like 'Install*' -and $sections[$_].Default } | ForEach-Object { $sections[$_].Default }
  [array] $profileKeys = $sections.Keys | Where-Object { $_ -match '^Profile\d+$' -and $sections[$_].Path }
  foreach ($key in $profileKeys) {
    $values = $sections[$key]
    $path = $values.Path
    $isDefault = if ($defaults) { $defaults -contains $path } else { $values.Default -eq '1' -or $profileKeys.Count -eq 1 }
    if ($values.IsRelative -ne '0') { $path = Join-Path $root $path.Replace('/', '\') }
    if (Test-Path -LiteralPath $path -PathType Container) {
      [pscustomobject] @{ Browser = $Browser; Name = $values.Name; Path = $path; IsDefault = $isDefault }
    }
  }
}

# None: no user.js. Other: not from this package. Changed: from this package, then edited. Installed: as installed.
function Get-UserJsState([string] $File) {
  if (-not (Test-Path -LiteralPath $File)) { return 'None' }
  $text = [IO.File]::ReadAllText($File, $utf8)
  $start = $text.LastIndexOf($marker)
  if ($start -lt 0) { return 'Other' }
  if ($text.Substring($start + $marker.Length).Trim() -eq (Get-TextHash $text.Substring(0, $start))) { return 'Installed' }
  return 'Changed'
}

# Moves a user.js out of the way without ever replacing an older copy
function Move-UserJs([string] $File, [string] $Suffix) {
  $target = "$File.$Suffix"
  if (Test-Path -LiteralPath $target) { $target = "$target-$(Get-Date -Format 'yyyyMMdd-HHmmss')" }
  Move-Item -LiteralPath $File -Destination $target
  return $target
}
