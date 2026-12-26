$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://download.cyberghostvpn.com/windows/webinstaller/8'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = \[version\] )'.*'" = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The list that the installer itself uses to find the newest version
    $version = (Invoke-RestMethod "$downloads/version.json").live.version
    if ($version -notmatch '^\d+(\.\d+){3}$') { throw "Unexpected version '$version' in version.json" }

    @{ URL32 = "$downloads/WebInstaller.exe"; Version = $version; AppVersion = $version }
}

update -ChecksumFor 32
