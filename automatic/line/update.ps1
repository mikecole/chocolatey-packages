$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Full LINE installer (NSIS, supports /S). The old win/new/LineInst.exe URL now serves
# an interactive downloader stub. This URL is listed in
# https://desktop.line-scdn.net/win/bin/real/installer/installer.json
$url = 'https://desktop.line-scdn.net/win/bin/real/installer/LineInst.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(^[$]checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
        }
     }
}

function global:au_GetLatest {
    $temp_file = Join-Path $env:TEMP 'LineInst.exe'
    Invoke-WebRequest $url -OutFile $temp_file -UseBasicParsing

    $info = (Get-Item $temp_file).VersionInfo
    if ($info.FileDescription -ne 'LINE') {
        throw "Expected the full LINE installer at $url but got '$($info.FileDescription)' $($info.FileVersion)"
    }
    $version = '{0}.{1}.{2}.{3}' -f $info.FileMajorPart, $info.FileMinorPart, $info.FileBuildPart, $info.FilePrivatePart

    # Checksum the file already downloaded, rather than downloading ~80 MB again
    $checksum = (Get-FileHash $temp_file -Algorithm SHA256).Hash.ToLower()
    Remove-Item $temp_file -Force

    @{ URL = $url; Version = $version; Checksum32 = $checksum; ChecksumType32 = 'sha256' }
}

update -NoCheckUrl -ChecksumFor none
