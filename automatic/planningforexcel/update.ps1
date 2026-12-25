$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://clickonce.adaptiveinsights.com/planning/latest/WorkdayAdaptivePlanningExcelSetup.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same. Only the installer itself has the version.
    $installer = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).exe"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $installer)
        $version = "$((Get-Item $installer).VersionInfo.FileVersion)".Trim()
    } finally {
        Remove-Item $installer -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+){3}$') { throw "Unexpected version in the installer: $version" }

    @{ URL32 = $url; Version = $version }
}

update -ChecksumFor 32
