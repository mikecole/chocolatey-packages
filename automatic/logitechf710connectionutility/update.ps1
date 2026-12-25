$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"          = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"     = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # Logitech has not released a new version since 2016, and its support page has no list of downloads that a
    # script can read, so this only checks that the download still works
    @{
        URL32   = 'https://download01.logi.com/web/ftp/pub/techsupport/joystick/F710ConnectUtility_2.15.264.exe'
        Version = '2.15.264'
    }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 32 would leave the download in the tools folder, and so in the package
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
