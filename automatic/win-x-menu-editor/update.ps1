$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'https://winaero.com'

function global:au_SearchReplace {
    @{
        'tools\VERIFICATION.txt' = @{
            "(?i)(^\s*Version:\s*)(.*)"    = "`${1}$($Latest.Version)"
            "(?i)(^\s*checksum32:\s*)(.*)" = "`${1}$($Latest.Checksum32)"
        }
    }
}

# The site only gives the zip to a browser that comes from its download page. The author allows the package to do
# this, and to include the zip: see LICENSE.txt.
function global:au_BeforeUpdate {
    $zip = Join-Path $PSScriptRoot 'tools\WinXMenuEditorRelease.zip'
    Invoke-WebRequest $Latest.URL32 -OutFile $zip -UseBasicParsing -UserAgent 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' `
        -Headers @{ Referer = "$site/download.php?view.21" }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        if (-not $archive.GetEntry('WinXEditor.exe')) { throw 'WinXEditor.exe is not in the zip' }
    } finally { $archive.Dispose() }
    $Latest.Checksum32 = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
}

function global:au_GetLatest {
    # The program checks this address for new versions
    $version = "$(Invoke-RestMethod "$site/updates/winxeditor.txt" -UserAgent 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)')".Trim()
    if ($version -notmatch '^\d+(\.\d+){1,3}$') { throw 'No version at the address that the program checks for updates' }

    @{ URL32 = "$site/downloads/WinXMenuEditorRelease.zip"; Version = $version }
}

# The site refuses a link check without the referrer, and the download itself is the check
update -NoCheckUrl -ChecksumFor none
