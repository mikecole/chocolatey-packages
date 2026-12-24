$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$versions = 'https://webpath.iche2.com/app/gai/download.json'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"     = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $latest = (Invoke-RestMethod $versions).windows.Official
    if ($latest.url -notmatch '/Gai-(\d+(\.\d+)+)-Setup\.exe$') { throw "Unexpected download link: $($latest.url)" }

    @{ URL64 = $latest.url; Version = $Matches[1] }
}

update -ChecksumFor 64
