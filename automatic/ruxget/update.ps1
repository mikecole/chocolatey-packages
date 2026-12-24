$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$versions = 'https://hidaydream.cloud/update/ruxget.json'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"          = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"     = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $latest = Invoke-RestMethod $versions
    if ($latest.url -notmatch '/Ruxget-(\d+(\.\d+)+)-Windows-Setup\.exe$') { throw "Unexpected download link: $($latest.url)" }

    @{ URL32 = $latest.url; Version = $Matches[1] }
}

update -ChecksumFor 32
