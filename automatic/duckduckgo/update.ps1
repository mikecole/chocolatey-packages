$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-g[et] \[version\] )('[\d.]+')"   = "`$1'$($Latest.Version)'"
        }
    }
}

# The install script downloads to its own folder, so get the checksum here. The file is about 950 MB
function global:au_BeforeUpdate {
    $ProgressPreference = 'SilentlyContinue' # Showing the progress makes the download many times slower
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

function global:au_GetLatest {
    # The file that the app itself uses to look for updates
    $page = Invoke-WebRequest 'https://windows-cdn.duck.com/d5c04536-5379-4709-8d19-d13fdd456ff6/DuckDuckGo.appinstaller' -UseBasicParsing
    $text = if ($page.Content -is [byte[]]) { [Text.Encoding]::UTF8.GetString($page.Content) } else { $page.Content }
    if ($text -notmatch 'Uri="(https://windows-cdn\.duck\.com/[0-9a-f-]+/(\d+(?:\.\d+){3})/DuckDuckGo_\2\.msixbundle)"') { throw 'No download link found' }

    @{ URL64 = $Matches[1]; Version = $Matches[2] }
}

update -ChecksumFor none
