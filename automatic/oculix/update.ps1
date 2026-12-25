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
    $release = Invoke-RestMethod 'https://api.github.com/repos/oculix-org/Oculix/releases/latest'
    $jar = $release.assets | Where-Object { $_.name -match '^oculixide-[\d.]+-windows\.jar$' } | Select-Object -First 1
    if (-not $jar) { throw "No jar for Windows in release $($release.tag_name)" }

    @{ URL64 = $jar.browser_download_url; Version = $release.tag_name -replace '^v' }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 64 would leave the download in the tools folder, and so in the package
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

update -ChecksumFor none
