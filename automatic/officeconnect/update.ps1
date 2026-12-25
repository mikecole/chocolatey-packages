$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://clickonce.adaptiveinsights.com/officeconnect/latest/OfficeConnectSetup.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same. Only the installer itself has the version. Take the checksum here
    # too: to get it, AU would run the install script, which stops when Excel isn't installed.
    $installer = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).exe"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $installer)
        $version = "$((Get-Item $installer).VersionInfo.FileVersion)".Trim()
        $checksum = (Get-FileHash $installer -Algorithm SHA256).Hash.ToLower()
    } finally {
        Remove-Item $installer -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+){3}$') { throw "Unexpected version in the installer: $version" }

    @{ URL32 = $url; Version = $version; Checksum32 = $checksum }
}

update -NoCheckUrl -ChecksumFor none
