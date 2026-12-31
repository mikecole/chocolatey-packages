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

# The install script downloads to its own folder, so get the checksum here. The file is about 950 MB, and
# Get-RemoteChecksum takes more than ten minutes for it, because it shows its progress
function global:au_BeforeUpdate {
    $file = [IO.Path]::GetTempFileName()
    try {
        (New-Object Net.WebClient).DownloadFile($Latest.URL64, $file)
        $Latest.Checksum64 = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    } finally { Remove-Item $file -ErrorAction SilentlyContinue }
}

function global:au_GetLatest {
    # The file that the app itself uses to look for updates
    $page = Invoke-WebRequest 'https://windows-cdn.duck.com/d5c04536-5379-4709-8d19-d13fdd456ff6/DuckDuckGo.appinstaller' -UseBasicParsing
    $text = if ($page.Content -is [byte[]]) { [Text.Encoding]::UTF8.GetString($page.Content) } else { $page.Content }
    if ($text -notmatch 'Uri="(https://windows-cdn\.duck\.com/[0-9a-f-]+/(\d+(?:\.\d+){3})/DuckDuckGo_\2\.msixbundle)"') { throw 'No download link found' }

    @{ URL64 = $Matches[1]; Version = $Matches[2] }
}

update -ChecksumFor none
