$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_BeforeUpdate {
    # The install script saves its download in the package, so AU must not run it for the checksum
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The Office Deployment Tool, which installs the current OneNote
    $page = (Invoke-WebRequest 'https://www.microsoft.com/en-us/download/details.aspx?id=49117' -UseBasicParsing).Content
    if ($page -notmatch 'https://download\.microsoft\.com/[^"\s]+/officedeploymenttool_(\d+)-(\d+)\.exe') { throw 'No Office Deployment Tool found' }

    @{ URL32 = $Matches[0]; Version = "16.0.$($Matches[1]).$($Matches[2])" }
}

update -ChecksumFor none
