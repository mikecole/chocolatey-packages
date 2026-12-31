$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'q.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Not every release has a Windows installer
    $releases = Invoke-RestMethod 'https://api.github.com/repos/harelba/q/releases?per_page=50'
    $release = $releases | Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^v?(\d+\.\d+\.\d+)$' -and ($_.assets.name -like 'q-text-as-data-*.msi') } | Select-Object -First 1
    if (-not $release) { throw 'No release with a Windows download' }
    $null = $release.tag_name -match '^v?(\d+\.\d+\.\d+)$'
    $version = $Matches[1]
    $asset = $release.assets | Where-Object { $_.name -eq "q-text-as-data-$version.msi" }
    if (-not $asset) { throw "No Windows download in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $version; ReleaseNotes = $release.html_url }
}

# GitHub has no checksums for older releases like this one
function global:au_BeforeUpdate { $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64 }

update -ChecksumFor none
