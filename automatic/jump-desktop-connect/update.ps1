$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://mirror.jumpdesktop.com/downloads/connect/JumpDesktopConnect.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"          = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"     = "`$1'$($Latest.Checksum32)'"
        }
    }
}

# The version is in the program's file details, which are near the start of the file,
# so there is no need to download all of it
function global:Get-RemoteFileVersion([string] $Url, [string] $Field, [int] $Bytes) {
    $request = [Net.WebRequest]::Create($Url)
    $request.AddRange(0, $Bytes - 1)
    $response = $request.GetResponse()
    $memory = New-Object IO.MemoryStream
    try { $response.GetResponseStream().CopyTo($memory) } finally { $response.Close() }
    $text = [Text.Encoding]::GetEncoding(28591).GetString($memory.ToArray()) -replace "`0", ''
    if ($text -notmatch "$Field\s*(\d+(\.\d+)+)") { throw "No $Field in the first $Bytes bytes of $Url" }
    $Matches[1]
}

function global:au_GetLatest {
    # The link is always the same
    @{ URL32 = $url; Version = (Get-RemoteFileVersion $url 'FileVersion' 6MB) -replace '^(\d+\.\d+\.\d+)\.0$', '$1' }
}

update -ChecksumFor 32
