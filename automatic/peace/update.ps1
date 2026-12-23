$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The download URL has no version in it: it always serves the latest exe, so read the version from the file
$url = 'https://downloads.sourceforge.net/project/peace-equalizer-apo-extension/Peace.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $temp_file = Join-Path $env:TEMP 'Peace.exe'
    # SourceForge answers browsers with a web page instead of the file
    Invoke-WebRequest $url -OutFile $temp_file -UseBasicParsing -UserAgent 'chocolatey-au'

    $info = (Get-Item $temp_file).VersionInfo
    if ($info.ProductName -ne 'Peace') {
        throw "Expected Peace.exe at $url but got '$($info.ProductName)' $($info.FileVersion)"
    }
    $version = '{0}.{1}.{2}.{3}' -f $info.FileMajorPart, $info.FileMinorPart, $info.FileBuildPart, $info.FilePrivatePart

    # Checksum the file already downloaded, rather than downloading it again
    $checksum = (Get-FileHash $temp_file -Algorithm SHA256).Hash.ToLower()
    Remove-Item $temp_file -Force

    @{ URL32 = $url; Version = $version; Checksum32 = $checksum; ChecksumType32 = 'sha256' }
}

update -NoCheckUrl -ChecksumFor none
