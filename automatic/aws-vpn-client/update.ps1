$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"       = "`$1'$($Latest.Checksum64)'"
            "(?i)(^\s*\`$urlArm64\s*=\s*)('.*')"      = "`$1'$($Latest.UrlArm64)'"
            "(?i)(^\s*\`$checksumArm64\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumArm64)'"
            "(-gt \[version\] )('[\d.]+')"            = "`$1'$($Latest.AppVersion)'"
        }
    }
}

function global:au_GetLatest {
    # The release notes have the newest version first, with a checksum after each download link
    $notes = 'https://docs.aws.amazon.com/vpn/latest/clientvpn-user/client-vpn-connect-windows-release-notes.html'
    $page = (Invoke-WebRequest $notes -UseBasicParsing).Content

    $files = foreach ($name in 'WPF/{0}/AWS_VPN_Client', 'WPF_ARM64/{0}/AWS_VPN_Client_ARM64') {
        $link = 'href="(https://[a-z0-9]+\.cloudfront\.net/' + ($name -f '(\d+\.\d+\.\d+)') + '\.msi)"'
        # Not past the next link, so that it can't take the checksum of another file
        if ($page -notmatch "$link(?:(?!href=)[\s\S])*?sha256:\s*([0-9a-f]{64})\b") { throw "No download with a checksum for $name" }
        @{ Url = $Matches[1]; Version = $Matches[2]; Checksum = $Matches[3] }
    }
    if ($files[0].Version -ne $files[1].Version) { throw "x64 is $($files[0].Version), but ARM64 is $($files[1].Version)" }

    @{
        URL64 = $files[0].Url; Checksum64 = $files[0].Checksum
        UrlArm64 = $files[1].Url; ChecksumArm64 = $files[1].Checksum
        Version = $files[0].Version; AppVersion = $files[0].Version
    }
}

update -ChecksumFor none
