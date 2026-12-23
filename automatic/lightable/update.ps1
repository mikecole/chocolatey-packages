$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://hidaydream.cloud/lightable/en/'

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
    if ($html -notmatch 'href="(/lightable/download/Lightable-Setup-(\d+(\.\d+)+)\.exe)"') { throw "No download link on $page" }

    @{ URL64 = "https://hidaydream.cloud$($Matches[1])"; Version = $Matches[2] }
}

update -ChecksumFor 64
