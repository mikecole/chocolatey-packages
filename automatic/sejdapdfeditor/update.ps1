$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://www.sejda.com/desktop'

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
    if ($html -notmatch 'sejda-desktop_(\d+(?:\.\d+)+)_x64\.msi') { throw "No download link on $page" }

    @{ URL64 = "https://downloads.sejda-cdn.com/$($Matches[0])"; Version = $Matches[1] }
}

update -ChecksumFor 64
