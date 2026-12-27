$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(url64bit\s*=\s*)'.*_x86_64\.tar\.gz'" = "`$1'$($Latest.URL64)'"
            "(?i)(url64bit\s*=\s*)'.*_arm64\.tar\.gz'"  = "`$1'$($Latest.URLArm64)'"
            "(?i)(^  checksum64     = )'.*'"            = "`$1'$($Latest.Checksum64)'"
            "(?i)(^  checksum64 = )'.*'"                = "`$1'$($Latest.ChecksumArm64)'"
        }
        'helm-docs.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/norwoodj/helm-docs/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $result = @{ Version = $Matches[1]; ReleaseNotes = $release.html_url }
    foreach ($type in @{ Name = '64'; File = 'x86_64' }, @{ Name = 'Arm64'; File = 'arm64' }) {
        $file = "helm-docs_$($result.Version)_Windows_$($type.File).tar.gz"
        $asset = $release.assets | Where-Object { $_.name -eq $file }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $file with a checksum in $($release.tag_name)" }
        $result["Checksum$($type.Name)"] = $Matches[1]
        $result["URL$($type.Name)"] = $asset.browser_download_url
    }
    $result
}

update -ChecksumFor none
