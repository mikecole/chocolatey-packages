$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
        'folo.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # The repository also has releases of the mobile app
    $release = Invoke-RestMethod 'https://api.github.com/repos/RSSNext/Folo/releases?per_page=50' | ForEach-Object { $_ } |
      Where-Object { -not $_.prerelease -and -not $_.draft -and $_.tag_name -match '^desktop/v\d+\.\d+\.\d+$' } |
      Sort-Object { [version] ($_.tag_name -replace '^desktop/v') } -Descending | Select-Object -First 1
    if (-not $release) { throw 'Did not find a release of the desktop app' }
    $version = $release.tag_name -replace '^desktop/v'
    $asset = $release.assets | Where-Object { $_.name -eq "Folo-$version-windows-x64.exe" }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No installer with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; AppVersion = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
