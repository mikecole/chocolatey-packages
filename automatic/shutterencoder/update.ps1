$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The vendor deletes old installers at each release, so take the current link from the home page.
# It is relative and has spaces in it: href="Shutter Encoder 20.6 Windows 64bits.exe"
$site = 'https://www.shutterencoder.com/'
$linkPattern = 'href\s*=\s*"(Shutter Encoder (\d+(?:\.\d+)+) Windows 64bits\.exe)"'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $page = Invoke-WebRequest $site -UseBasicParsing
    $link = [regex]::Matches($page.Content, $linkPattern) |
        Sort-Object { [version] $_.Groups[2].Value } -Descending |
        Select-Object -First 1
    if (-not $link) { throw "No 'Shutter Encoder <version> Windows 64bits.exe' link on $site" }

    $url = $site + [uri]::EscapeDataString($link.Groups[1].Value)

    # For a missing file the site answers 200 with a web page, whose checksum must not end up in the package
    $contentType = (Invoke-WebRequest $url -Method Head -UseBasicParsing).Headers['Content-Type']
    if ("$contentType" -notmatch '^application/') { throw "$url is not an installer but '$contentType'" }

    @{ URL64 = $url; Version = $link.Groups[2].Value }
}

update -NoCheckUrl -ChecksumFor 64
