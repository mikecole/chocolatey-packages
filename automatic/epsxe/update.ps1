$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://www.epsxe.com/download.php'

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
    if ($html -notmatch 'href="(https://www\.epsxe\.com/files/[^"]+\.zip)"><b>ePSXe v(\d+(?:\.\d+)+) Windows<') { throw "No download link on $page" }

    @{ URL32 = $Matches[1]; Version = $Matches[2] }
}

update -ChecksumFor 32
