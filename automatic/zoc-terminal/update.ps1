$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$history = 'https://www.emtec.com/zoc/versionhistory.html'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'zoc-terminal.nuspec' = @{
            '(\* Package version ).*' = "`${1}$($Latest.Version) is ZOC $($Latest.ZocVersion)."
        }
    }
}

function global:au_GetLatest {
    $html = (Invoke-WebRequest $history -UseBasicParsing).Content -replace '<[^>]*>', ' '
    if ($html -notmatch 'Version\s+(\d+)\.(\d\d)\.(\d+)\s+\(released') { throw "No version on $history" }

    # 9.05.1 is 9.5.1 in a package version, and zoc9051 in the file name
    @{
        URL64      = "https://www.emtec.com/downloads/zoc/zoc$($Matches[1])$($Matches[2])$($Matches[3])_x64.exe"
        Version    = "$($Matches[1]).$([int] $Matches[2]).$($Matches[3])"
        ZocVersion = "$($Matches[1]).$($Matches[2]).$($Matches[3])"
    }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 64 would leave the download in the tools folder, and so in the package
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

update -ChecksumFor none
