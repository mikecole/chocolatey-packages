$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://securesafe.com/files'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    if ($html -notmatch 'https://app\.securesafe\.com/app/download/SecureSafe-Files-(\d+(?:\.\d+)+)\.exe') { throw "No download link on $page" }

    @{ URL64 = $Matches[0]; Version = $Matches[1] }
}

# The server answers 503 to some requests, so skip the extra one that only checks the link: the download is the check
update -NoCheckUrl -ChecksumFor 64
