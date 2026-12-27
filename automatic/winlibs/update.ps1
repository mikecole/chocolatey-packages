$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'winlibs.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
            '(GCC )[\d.]+( with MinGW-w64 )[\d.]+' = "`${1}$($Latest.Gcc)`${2}$($Latest.Mingw)"
            '(LLVM )[\d.]+( with Clang)' = "`${1}$($Latest.Llvm)`$2"
        }
    }
}

function global:au_GetLatest {
    # Several editions are released side by side. This package has the one with POSIX threads, UCRT and LLVM.
    $releases = foreach ($page in 1..3) { (Invoke-RestMethod "https://api.github.com/repos/brechtsanders/winlibs_mingw/releases?per_page=50&page=$page") }
    $newest = $releases | ForEach-Object {
        if (-not $_.prerelease -and $_.tag_name -match '^(\d+\.\d+\.\d+)posix-(\d+\.\d+\.\d+)-(\d+\.\d+\.\d+)-ucrt-r(\d+)$') {
            @{ Release = $_; Version = [version] "$($Matches[1]).$($Matches[4])"; Gcc = $Matches[1]; Llvm = $Matches[2]; Mingw = $Matches[3]; Revision = $Matches[4] }
        }
    } | Sort-Object { $_.Version } | Select-Object -Last 1
    if (-not $newest) { throw 'No release with POSIX threads, UCRT and LLVM' }

    $result = @{ Version = $newest.Version.ToString(); ReleaseNotes = $newest.Release.html_url; Gcc = $newest.Gcc; Llvm = $newest.Llvm; Mingw = $newest.Mingw }
    foreach ($type in @{ Bits = '32'; Name = 'i686-posix-dwarf' }, @{ Bits = '64'; Name = 'x86_64-posix-seh' }) {
        $file = "winlibs-$($type.Name)-gcc-$($newest.Gcc)-llvm-$($newest.Llvm)-mingw-w64ucrt-$($newest.Mingw)-r$($newest.Revision).7z"
        $asset = $newest.Release.assets | Where-Object { $_.name -eq $file }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $file with a checksum in $($newest.Release.tag_name)" }
        $result["Checksum$($type.Bits)"] = $Matches[1]
        $result["URL$($type.Bits)"] = $asset.browser_download_url
    }
    $result
}

update -ChecksumFor none
