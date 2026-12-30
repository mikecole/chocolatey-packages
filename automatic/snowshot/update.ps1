$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
        'snowshot.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # The project also has releases of other apps
    $release = Invoke-RestMethod 'https://api.github.com/repos/mg-chao/snow-shot/releases?per_page=50' | ForEach-Object { $_ } |
        Where-Object { -not $_.prerelease -and -not $_.draft -and $_.tag_name -match '^v(\d+\.\d+\.\d+)_snow-shot$' } |
        Select-Object -First 1
    if ("$($release.tag_name)" -notmatch '^v(\d+\.\d+\.\d+)_snow-shot$') { throw 'No release found' }
    $version = $Matches[1]
    $latest = @{ Version = $version; AppVersion = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = "snow-shot-${version}-windows-x64-offline.exe" }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }
    $latest
}

update -ChecksumFor none
