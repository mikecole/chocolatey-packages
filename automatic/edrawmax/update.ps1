$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestDownload = 'https://download.wondershare.com/cbs_down/edraw-max_64bit_full5371.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"     = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum64)'"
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
    # The newest setup has a fixed link, but it's also available under a link with the version, so use that
    $version = Get-RemoteFileVersion $latestDownload 'ProductVersion' 2MB
    $url = 'https://download.wondershare.com/cbs_down/edraw-max_64bit_{0}_full5371.exe' -f ($version -replace '^(\d+\.\d+\.\d+)\.\d+$', '$1')
    $sizes = $latestDownload, $url | ForEach-Object {
        $request = [Net.WebRequest]::Create($_)
        $request.Method = 'HEAD'
        $response = $request.GetResponse()
        $response.ContentLength
        $response.Close()
    }
    if ($sizes[0] -ne $sizes[1]) { throw "$url is not the same file as $latestDownload" }

    @{ URL64 = $url; Version = $version }
}

update -ChecksumFor 64
