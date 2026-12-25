$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'https://www.jetaudio.com'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The file name has the version without dots, such as JAD8112_PLUS.exe for 8.1.12
    $page = (New-Object Net.WebClient).DownloadString("$site/download/")
    $links = [regex]::Matches($page, '"(?:https?://www\.jetaudio\.com)?(/download/[^"]+/JAD(\d)(\d)(\d+)_PLUS\.exe)"')
    $latest = $links | Sort-Object { [version] "$($_.Groups[2]).$($_.Groups[3]).$($_.Groups[4])" } | Select-Object -Last 1
    if (-not $latest) { throw 'No jetAudio Plus setup on the download page' }

    @{ URL32 = "$site$($latest.Groups[1])"; Version = "$($latest.Groups[2]).$($latest.Groups[3]).$($latest.Groups[4])" }
}

update -ChecksumFor 32
