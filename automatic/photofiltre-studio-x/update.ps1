$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://www.photofiltre-studio.com/download.htm'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The page also has PhotoFiltre 11, which is another program
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    if ($html -notmatch 'href="(utils/pfsx-setup-fr-(\d+(\.\d+)+)\.exe)"') { throw "No PhotoFiltre Studio X setup on $page" }

    @{ URL32 = "https://www.photofiltre-studio.com/$($Matches[1])"; Version = $Matches[2] }
}

update -ChecksumFor 32
