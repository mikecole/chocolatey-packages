$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://d1.easeus.com/tb/free'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:Test-Installer([string] $Version) {
    try {
        $response = Invoke-WebRequest "$downloads/TodoBackup${Version}_free.exe" -Method Head -UseBasicParsing
        return $response.StatusCode -eq 200
    } catch {
        # Versions that don't exist give 403
        $status = [int] $_.Exception.Response.StatusCode
        if ($status -in 403, 404) { return $false }
        throw
    }
}

function global:au_GetLatest {
    # The website only links to a small downloader. The full installers have the version in their name,
    # but no page lists them all, so look for the versions that can follow the current one.
    $script = Get-Content "$PSScriptRoot\tools\chocolateyInstall.ps1" -Raw
    if ($script -notmatch 'TodoBackup(\d+)\.(\d+)\.(\d+)_free\.exe') { throw 'No version in the current URL' }
    $current = [version] "$($Matches[1]).$($Matches[2]).$($Matches[3])"
    $major, $minor, $patch = $current.Major, $current.Minor, $current.Build

    $candidates = @(1..3 | ForEach-Object { "$major.$minor.$($patch + $_)" })
    $candidates += 1..5 | ForEach-Object { "$major.$($minor + $_).0" }
    $candidates += 0..5 | ForEach-Object { "$($major + 1).$_.0" }

    # Newer versions that the history page does list
    $page = Invoke-WebRequest 'https://www.easeus.com/backup-software/version-update-history.html' -UseBasicParsing
    $candidates += [regex]::Matches($page.Content, 'Version:\s*(\d{2}\.\d+\.\d+)\b') | ForEach-Object { $_.Groups[1].Value }

    if (-not (Test-Installer $current)) { throw "The installer of $current is gone" }
    $newest = $candidates | Select-Object -Unique | Where-Object { [version] $_ -gt $current } |
        Sort-Object { [version] $_ } -Descending | Where-Object { Test-Installer $_ } | Select-Object -First 1

    if (-not $newest) {
        [xml] $nuspec = Get-Content "$PSScriptRoot\todobackup.nuspec"
        return @{ URL32 = "$downloads/TodoBackup${current}_free.exe"; Version = $nuspec.package.metadata.version }
    }

    # The app has another version than its file name, for example 2026.2 for 18.1.0
    $url = "$downloads/TodoBackup${newest}_free.exe"
    $file = Join-Path $env:TEMP "TodoBackup${newest}_free.exe"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $file)
        $version = (Get-Item $file).VersionInfo.ProductVersion.Trim()
    } finally {
        Remove-Item $file -ErrorAction Ignore
    }
    if ($version -notmatch '^20\d\d(\.\d+)+$') { throw "Unexpected product version '$version'" }

    @{ URL32 = $url; Version = $version }
}

function global:au_BeforeUpdate {
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
