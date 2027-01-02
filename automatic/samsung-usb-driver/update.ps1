$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://developer.samsung.com/android-usb-driver'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # Each version has its own link, which redirects to a download address that expires
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    [array] $links = [regex]::Matches($html, '<a [^>]*data-file-type="android_usb_driver"[^>]*>') | ForEach-Object { $_.Value }
    if ($links.Count -ne 1) { throw "Expected one driver download on $page, but found $($links.Count)" }
    if ($links[0] -notmatch 'for Windows v(\d+(\.\d+)+)"') { throw "No version in the download link on $page" }
    $version = $Matches[1]
    if ($links[0] -notmatch 'href="(/SDP/file/[0-9a-f-]+)"') { throw "Unexpected download link on $page" }

    @{ URL32 = "https://developer.samsung.com$($Matches[1])"; Version = $version }
}

update -ChecksumFor 32
