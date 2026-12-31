$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'htmlq.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/mgdm/htmlq/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset = $release.assets | Where-Object { $_.name -eq "htmlq-x86_64-windows.zip" }
    if (-not $asset) { throw "No Windows download in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $version; ReleaseNotes = $release.html_url }
}

# GitHub has no checksums for older releases like this one
function global:au_BeforeUpdate { $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64 }

update -ChecksumFor none
