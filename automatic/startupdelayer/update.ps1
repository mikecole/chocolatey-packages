$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://downloads.startupdelayer.com'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = \[version\] )'.*'"   = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The publisher's list has the version and the checksum. The installer's link is always the same.
    $manifest = Invoke-RestMethod "$downloads/download-manifest.json"
    if ($manifest.version -notmatch '^\d+(\.\d+)+$') { throw "Unexpected version: $($manifest.version)" }
    if ($manifest.primaryInstallerSha256 -notmatch '^[0-9a-f]{64}$') { throw 'No checksum for the installer' }

    @{
        URL64      = "$downloads/$($manifest.primaryInstaller)"
        Version    = $manifest.version
        AppVersion = $manifest.version
        Checksum64 = $manifest.primaryInstallerSha256
    }
}

update -NoCheckUrl -ChecksumFor none
