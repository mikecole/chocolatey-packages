$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'vulkan-runtime.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $version = (Invoke-RestMethod 'https://vulkan.lunarg.com/sdk/latest/windows.json').windows
    if ($version -notmatch '^\d+\.\d+\.\d+\.\d+$') { throw "Unexpected version: $version" }
    $name = "VulkanRT-X64-$version-Installer.exe"
    $file = Invoke-RestMethod "https://sdk.lunarg.com/sdk/sha/$version/windows/$name.json"
    if ($file.sha -notmatch '^[0-9a-f]{64}$') { throw "No checksum for $name" }
    @{
        Version      = $version
        URL64        = "https://sdk.lunarg.com/sdk/download/$version/windows/$name"
        Checksum64   = $file.sha
        ReleaseNotes = "https://vulkan.lunarg.com/doc/sdk/$version/windows/release_notes.html"
    }
}

update -ChecksumFor none
