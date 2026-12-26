$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
        'libusb-win32.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # There are also releases for tests, with other tags
    $release = Invoke-RestMethod 'https://api.github.com/repos/mcuee/libusb-win32/releases?per_page=30' | ForEach-Object { $_ } |
        Where-Object { -not $_.prerelease -and -not $_.draft -and $_.tag_name -match '^release_\d+(\.\d+){2,3}$' } |
        Sort-Object { [version] $_.tag_name.Substring(8) } -Descending | Select-Object -First 1
    if (-not $release) { throw 'No release found' }
    $version = $release.tag_name.Substring(8)
    $asset = $release.assets | Where-Object { $_.name -eq "libusb-win32-devel-filter-$version.exe" }
    if (-not $asset) { throw "No installer in $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor 32
