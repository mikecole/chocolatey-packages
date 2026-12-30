$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"

$pp = Get-PackageParameters
$selectedBrowsers = if ($pp.Browser) { @("$($pp.Browser)".ToLower() -split '[,;]' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) } else { @('firefox') }
$unknown = @($selectedBrowsers | Where-Object { -not $browsers.Contains($_) })
if ($unknown) { throw "Unknown browser in /Browser: $($unknown -join ', '). Use one or more of: $($browsers.Keys -join ', ')" }

$allProfiles = @($browsers.Keys | ForEach-Object { Get-BrowserProfile $_ })
$candidates = @($allProfiles | Where-Object { $selectedBrowsers -contains $_.Browser })

# Profiles that already have it, which an upgrade keeps up to date without any parameters
$installed = @($allProfiles | Where-Object { (Get-UserJsState (Join-Path $_.Path 'user.js')) -in 'Installed', 'Changed' })

if ($pp.AllProfiles) {
  $chosen = $candidates
} elseif ($pp.Profile) {
  $names = @("$($pp.Profile)" -split '[,;]' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  $missing = @($names | Where-Object { $candidates.Name -notcontains $_ })
  if ($missing) { throw "No profile called $($missing -join ', ') in $($selectedBrowsers -join ', '). Found: $($candidates.Name -join ', ')" }
  $chosen = @($candidates | Where-Object { $names -contains $_.Name })
} elseif ($pp.Browser -or -not $installed) {
  $chosen = @($candidates | Where-Object { $_.IsDefault })
} else {
  $chosen = @()
}

$targets = @(@($installed) + @($chosen) | Where-Object { $_ } | Sort-Object Path -Unique)
if (-not $targets) {
  Write-Warning "$env:USERNAME has no $($selectedBrowsers -join ' or ') profile yet, so Betterfox isn't in use. Start the browser once, then run: choco install betterfox --force"
  return
}

foreach ($target in $targets) {
  $userJs = Join-Path $target.Path 'user.js'
  switch (Get-UserJsState $userJs) {
    'Other'   { Write-Warning "Kept your own user.js as $(Move-UserJs $userJs 'before-betterfox')" }
    'Changed' { Write-Warning "user.js was edited, so the edited file was kept as $(Move-UserJs $userJs 'edited'). Put your own settings in user-overrides.js, which this package adds to every new version." }
  }

  $text = [IO.File]::ReadAllText("$toolsDir\$($target.Browser).user.js", $utf8).TrimEnd() + "`r`n"
  $overrides = Join-Path $target.Path 'user-overrides.js'
  if (Test-Path -LiteralPath $overrides) {
    # The last value of a setting counts, so these win
    $text += "`r`n// From user-overrides.js`r`n" + [IO.File]::ReadAllText($overrides, $utf8).TrimEnd() + "`r`n"
    Write-Host "Added the settings in $overrides"
  }
  [IO.File]::WriteAllText($userJs, "$text$marker$(Get-TextHash $text)`r`n", $utf8)
  Write-Host "Installed Betterfox in the $($target.Browser) profile '$($target.Name)': $userJs"
}
Write-Host 'Restart the browser to use the new settings.'
