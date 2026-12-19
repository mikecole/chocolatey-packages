$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The download URL has no version in it: it always serves the latest installer.
# The vendor shows "7.10" on its site; the installer's FileVersion is 7.1.0.0,
# which is what the package version follows.
$url = 'https://www.resplendence.com/download/whocrashedSetup.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $temp_file = Join-Path $env:TEMP 'whocrashedSetup.exe'
    Invoke-WebRequest $url -OutFile $temp_file -UseBasicParsing

    $info = (Get-Item $temp_file).VersionInfo
    if ($info.FileDescription -notmatch 'WhoCrashed') {
        throw "Expected the WhoCrashed installer at $url but got '$($info.FileDescription)' $($info.FileVersion)"
    }
    $version = '{0}.{1}.{2}' -f $info.FileMajorPart, $info.FileMinorPart, $info.FileBuildPart
    if ($info.FilePrivatePart -ne 0) { $version += ".$($info.FilePrivatePart)" }

    # Checksum the file already downloaded, rather than downloading it again
    $checksum = (Get-FileHash $temp_file -Algorithm SHA256).Hash.ToLower()
    Remove-Item $temp_file -Force

    @{ URL32 = $url; Version = $version; Checksum32 = $checksum; ChecksumType32 = 'sha256' }
}

update -NoCheckUrl -ChecksumFor none
