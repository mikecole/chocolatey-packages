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

function global:au_BeforeUpdate {
    # Showing progress makes the 400 MB download take over ten minutes
    $global:ProgressPreference = 'SilentlyContinue'
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

function global:au_GetLatest {
    $page = Invoke-WebRequest 'https://orangedatamining.com/download/' -UseBasicParsing
    if ($page.Content -notmatch 'https://download\.biolab\.si/download/files/Orange3-(\d+(?:\.\d+)+)-x86_64\.exe') { throw 'No installer on the download page' }

    @{
        URL64   = $Matches[0]
        Version = $Matches[1]
    }
}

update -ChecksumFor none
