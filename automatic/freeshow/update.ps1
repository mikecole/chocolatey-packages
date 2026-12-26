$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
        'freeshow.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Skips the beta releases
    $release = Invoke-RestMethod 'https://api.github.com/repos/ChurchApps/FreeShow/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+(\.\d+)+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset = $release.assets | Where-Object { $_.name -eq "FreeShow-$version-x64.exe" }
    # GitHub gives the checksum, so there is no need to download the file
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw 'No installer with a checksum in the release' }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; AppVersion = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
