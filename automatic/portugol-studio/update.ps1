$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/UNIVALI-LITE/Portugol-Studio/releases/latest'
$assetPattern = '^portugol-studio-(\d+(\.\d+)+)-windows\.exe$'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    $asset = @($release.assets) | Where-Object { $_.name -match $assetPattern } | Select-Object -First 1
    if (-not $asset) { throw "No portugol-studio-<version>-windows.exe asset in release $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Version = $asset.name -replace $assetPattern, '$1' }
}

update -NoCheckUrl -ChecksumFor 32
