$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')" = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $page = Invoke-WebRequest 'https://www.uwe-sieber.de/usbtreeview_e.html' -UseBasicParsing
    if ($page.Content -notmatch 'USB Device Tree Viewer V(\d+)\.(\d+)\.(\d+)') { throw 'No version on the page' }
    $version = "$($Matches[1]).$($Matches[2]).$($Matches[3])"
    # The links on the page have no version, but the same files are there with one in their name
    $name = "https://www.uwe-sieber.de/files/UsbTreeView$($Matches[1])$($Matches[2])$($Matches[3])"
    @{ Version = $version; URL32 = "${name}_Win32.zip"; URL64 = "${name}_x64.zip" }
}

# The site refuses requests that follow each other quickly, so skip the extra check of the links
update -NoCheckUrl
