$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The zip's file name has no version in it, so take the version from the release tag.
# (The release's cadzinho.msi is missing SDL2_net.dll, so the package uses windows.zip.)
$latestRelease = 'https://api.github.com/repos/zecruel/CadZinho/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    if ($release.tag_name -notmatch '^v?(\d+(\.\d+)+)$') { throw "Unexpected CadZinho release tag '$($release.tag_name)'" }
    $version = $Matches[1]

    $asset = @($release.assets) | Where-Object { $_.name -eq 'windows.zip' } | Select-Object -First 1
    if (-not $asset) { throw "No windows.zip asset in CadZinho release $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
