$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'https://strokesplus.net'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*[$]url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*[$]checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

# The checksum is made here, because the site's compression breaks Chocolatey's download: see chocolateyInstall.ps1
function global:au_BeforeUpdate {
    $file = Join-Path $env:TEMP 'StrokesPlus.net_Setup.exe'
    $client = New-Object System.Net.WebClient
    try { $client.DownloadFile($Latest.URL64, $file) } finally { $client.Dispose() }
    $Latest.Checksum64 = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    Remove-Item $file
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest $site -UseBasicParsing).Content
    if ($page -notmatch 'href="/(StrokesPlus\.net_Setup_(\d+(\.\d+)+)\.exe)"') { throw 'No StrokesPlus.net installer on the download page' }

    @{ URL64 = "$site/$($Matches[1])"; Version = $Matches[2] }
}

update -ChecksumFor none
