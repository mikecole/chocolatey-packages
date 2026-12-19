$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# releases/latest skips drafts and pre-releases (MacType tags release candidates too)
$latestRelease = 'https://api.github.com/repos/snowie2000/mactype/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $asset = (Invoke-RestMethod $latestRelease).assets |
        Where-Object { $_.name -match '^MacTypeInstaller_(\d+(\.\d+)+)\.exe$' } |
        Select-Object -First 1
    if (-not $asset) { throw "No MacTypeInstaller_<version>.exe asset in the latest MacType release" }

    $version = $asset.name -replace '^MacTypeInstaller_(.+)\.exe$', '$1'

    @{ URL32 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 32
