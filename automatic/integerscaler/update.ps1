$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://tanalin.com/en/projects/integer-scaler/'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    # The page also links to all the older versions
    $newest = [regex]::Matches($html, 'https://dl\.tanalin\.com/[^"]*/IntegerScaler-(\d+(\.\d+)+)\.7z') |
        Sort-Object { [version] $_.Groups[1].Value } -Descending | Select-Object -First 1
    if (-not $newest) { throw "No download link on $page" }

    @{ URL32 = $newest.Value; Version = $newest.Groups[1].Value }
}

update -ChecksumFor 32
