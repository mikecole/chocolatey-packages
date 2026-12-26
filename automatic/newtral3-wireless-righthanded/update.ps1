$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'http://www.newtralmouse.com'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $page = Invoke-WebRequest "$site/download.html" -UseBasicParsing
    if ($page.Content -notmatch 'href="(Images3/NEWTRAL R_Mouse Wireless (\d+(?:\.\d+)+) Setup\.zip)"') { throw 'No right-handed wireless setup on the download page' }

    $url = "$site/$($Matches[1] -replace ' ', '%20')"
    $version = $Matches[2]

    # AU would get the checksum by running the install script, which needs 7-Zip
    @{ URL32 = $url; Version = $version; Checksum32 = Get-RemoteChecksum $url }
}

update -ChecksumFor none
