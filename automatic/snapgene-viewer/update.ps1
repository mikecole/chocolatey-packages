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
    # The page has the installers of older versions too
    $page = (Invoke-WebRequest 'https://www.snapgene.com/updates' -UseBasicParsing).Content
    $newest = [regex]::Matches($page, 'https://cdn\.snapgene\.com/downloads/SnapGene/[^"\s]+/snapgene_(\d+(?:\.\d+)+)_win\.exe') |
        Sort-Object { [version] $_.Groups[1].Value } -Descending | Select-Object -First 1
    if (-not $newest) { throw 'No installer for Windows found' }

    @{ URL64 = $newest.Value; Version = $newest.Groups[1].Value }
}

# The server refuses AU's check of the URL, which sends no user agent
update -ChecksumFor 64 -NoCheckUrl
