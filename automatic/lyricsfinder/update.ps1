$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url32 = 'https://www.mediahuman.com/files/LyricsFinder.exe'
$url64 = 'https://www.mediahuman.com/files/LyricsFinder-x64.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = \[version\] )'.*'"       = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*url\s*=\s*)('.*')"          = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"     = "`$1'$($Latest.Checksum32)'"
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
    # The links are always the same
    $version = Get-RemoteFileVersion $url64 'ProductVersion' 2MB
    $version32 = Get-RemoteFileVersion $url32 'ProductVersion' 2MB
    if ($version -ne $version32) { throw "The 32-bit setup is $version32 but the 64-bit setup is $version" }

    @{ URL32 = $url32; URL64 = $url64; Version = $version; AppVersion = $version }
}

update
