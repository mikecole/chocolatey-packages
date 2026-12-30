$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # xAI's own install script reads the newest version from here
    $version = "$(Invoke-RestMethod 'https://x.ai/cli/stable')".Trim()
    if ($version -notmatch '^\d+\.\d+\.\d+$') { throw "Unexpected version: $version" }

    @{ URL64 = "https://x.ai/cli/grok-$version-windows-x86_64.exe"; Version = $version }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 64 would leave the download in the tools folder, and so in the package
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

update -ChecksumFor none
