$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://update.send-anywhere.com/downloads'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The app's own update files. The file name has a build time instead of the version.
    $latest = @{}
    foreach ($bits in '32', '64') {
        $folder = if ($bits -eq '64') { "$downloads/x64" } else { $downloads }
        $yml = (New-Object Net.WebClient).DownloadString("$folder/latest.yml")
        if ($yml -notmatch '(?m)^version:\s*(\d+(\.\d+)+)\s*$') { throw "No version in $folder/latest.yml" }
        $latest["Version$bits"] = $Matches[1]
        if ($yml -notmatch '(?m)^path:\s*(\S+\.exe)\s*$') { throw "No file name in $folder/latest.yml" }
        $latest["URL$bits"] = "$folder/$($Matches[1])"
    }
    if ($latest.Version32 -ne $latest.Version64) { throw "The 32-bit version is $($latest.Version32), but the 64-bit version is $($latest.Version64)" }

    @{ URL32 = $latest.URL32; URL64 = $latest.URL64; Version = $latest.Version64 }
}

update -ChecksumFor all
