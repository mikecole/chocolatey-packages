$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $base = 'https://s3.amazonaws.com/session-manager-downloads/plugin'
    $version = "$(Invoke-RestMethod "$base/latest/VERSION")".Trim()
    if ($version -notmatch '^\d+(\.\d+){3}$') { throw "Unexpected version: $version" }

    @{ URL32 = "$base/$version/windows/SessionManagerPluginSetup.exe"; Version = $version }
}

function global:au_BeforeUpdate {
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
