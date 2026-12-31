$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.Version)'"
        }
        'winget-autoupdate.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/Romanitho/Winget-AutoUpdate/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset = @($release.assets | Where-Object { $_.name -eq "WAU.msi" })
    if ($asset.Count -ne 1 -or $asset[0].digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows download with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset[0].browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
