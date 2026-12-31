$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'proxybridge.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Windows, macOS and Linux have releases of their own, so the latest one can be for another system
    $releases = Invoke-RestMethod 'https://api.github.com/repos/InterceptSuite/ProxyBridge/releases?per_page=50'
    $release = $releases | Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -like '*Windows*' } | Select-Object -First 1
    if (-not $release) { throw 'No Windows release found' }
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)_Windows$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset64 = @($release.assets | Where-Object { $_.name -eq "ProxyBridge-Setup-$version.exe" })
    if ($asset64.Count -ne 1 -or $asset64[0].digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No 64-bit Windows download with a checksum in $($release.tag_name)" }
    $checksum64 = $Matches[1]

    @{ URL64 = $asset64[0].browser_download_url; Checksum64 = $checksum64; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
