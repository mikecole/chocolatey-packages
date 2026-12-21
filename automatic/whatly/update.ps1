$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/shakaran/whatly/releases/latest'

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
    $asset = @($release.assets) | Where-Object { $_.name -match '^whatly-(\d+(\.\d+)+)-x64\.msi$' } | Select-Object -First 1
    if (-not $asset) { throw "No whatly-<version>-x64.msi asset in Whatly release $($release.tag_name)" }

    $null = $asset.name -match '^whatly-(\d+(\.\d+)+)-x64\.msi$'
    @{ URL64 = $asset.browser_download_url; Version = $Matches[1] }
}

update -NoCheckUrl -ChecksumFor 64
