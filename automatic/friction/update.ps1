$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Friction also tags betas, release candidates and Flathub-only builds, so take the newest
# published, non-prerelease release that has a Windows setup asset.
$releases = 'https://api.github.com/repos/friction2d/friction/releases?per_page=30'
$assetPattern = '^friction-(\d+(\.\d+)+)-setup-win64\.exe$'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # Parentheses make Windows PowerShell 5.1 unroll the JSON array into separate releases
    $asset = (Invoke-RestMethod $releases) |
        Where-Object { -not $_.draft -and -not $_.prerelease } |
        ForEach-Object { $_.assets } |
        Where-Object { $_.name -match $assetPattern } |
        Select-Object -First 1
    if (-not $asset) { throw "No friction-<version>-setup-win64.exe asset in recent Friction releases" }

    $version = $asset.name -replace $assetPattern, '$1'

    @{ URL64 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
