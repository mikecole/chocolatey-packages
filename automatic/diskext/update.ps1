$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The source of the download page on learn.microsoft.com
    $page = Invoke-RestMethod 'https://raw.githubusercontent.com/MicrosoftDocs/sysinternals/main/sysinternals/downloads/diskext.md'
    if ($page -notmatch '# DiskExt v(\d+)\.(\d+)') { throw 'No version on the download page' }

    @{
        URL32   = 'https://download.sysinternals.com/files/DiskExt.zip'
        # 1.2 is 1.20 on the Chocolatey Community Repository
        Version = '{0}.{1}' -f $Matches[1], $Matches[2].PadRight(2, '0')
    }
}

update -ChecksumFor 32
