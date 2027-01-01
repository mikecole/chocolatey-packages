$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/goatpig/BitcoinArmory/releases/latest'
    $asset = $release.assets | Where-Object { $_.name -match '^armory_(\d+(?:\.\d+)+)_win64\.exe$' } | Select-Object -First 1
    if (-not $asset) { throw "No Windows installer in release $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $release.tag_name.TrimStart('v') }
}

update -ChecksumFor 64
