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
    $files = 'https://tunnelsassetsprod.blob.core.windows.net/cli'
    $newest = "$((Invoke-RestMethod "$files/cli-version.json").version)"
    # Such as 1.0.2214+1f0bfebb14: the download's address has all of it, the package only the part before the +
    if ($newest -notmatch '^(\d+\.\d+\.\d+)\+[0-9a-f]+$') { throw "Unexpected version: $newest" }

    @{ URL64 = "$files/$newest/devtunnel.exe"; Version = $Matches[1] }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 64 would leave the download in the tools folder, and so in the package
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

update -ChecksumFor none
