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
    $page = Invoke-WebRequest 'https://yumiusb.com/yumi-exfat/' -UseBasicParsing
    if ($page.Content -notmatch 'YUMI-exFAT-(\d+(?:\.\d+)+)\.exe') { throw 'No YUMI exFAT download on the page' }

    $version = $Matches[1]
    @{ URL32 = "https://yumiusb.com/?pdl_download=YUMI/YUMI-exFAT-$version.exe"; Version = $version }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 32 would leave the download in the tools folder, and so in the package
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
