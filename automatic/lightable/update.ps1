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
    # The links on hidaydream.cloud go to the newest version once there is one, so use the official copies on GitHub
    $release = Invoke-RestMethod 'https://api.github.com/repos/hesay77-cmyk/lightable/releases/latest'
    $exe = $release.assets | Where-Object { $_.name -match '^Lightable-Setup-[\d.]+\.exe$' } | Select-Object -First 1
    if (-not $exe) { throw "No installer in release $($release.tag_name)" }

    @{ URL64 = $exe.browser_download_url; Version = $release.tag_name -replace '^v' }
}

update -ChecksumFor 64
