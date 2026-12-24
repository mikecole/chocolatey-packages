$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestDownload = 'https://www.ashampoo.com/ashampoo_burning_studio_free_sm.exe'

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
    # The download link redirects to the setup, which has no version in its name
    $request = [Net.WebRequest]::Create($latestDownload)
    $request.AllowAutoRedirect = $false
    $response = $request.GetResponse()
    $url = $response.Headers['Location']
    $response.Close()
    if ($url -notmatch '/ashampoo_burning_studio_free_\d+\.exe$') { throw "Unexpected download link: $url" }

    @{ URL32 = $url; Version = Get-RemoteFileVersion $url 'ProductVersion' 3MB }
}

update -ChecksumFor 32
