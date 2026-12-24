<#
.SYNOPSIS
    Starts an update of the packages whose download no longer matches their checksum.

.DESCRIPTION
    Used by .github/workflows/check-downloads.yml. It finds the packages in automatic/ that download
    from a URL without their version, because the publisher replaces those files in place. URLs with a
    UUID or ULID don't count: those belong to one release. For each file it:
      1. Reads the URL and the SHA256 checksum from the package's install script.
      2. Asks the server for the file's date and size. If they are the same as last time, it uses the
         checksum from last time. Otherwise it downloads the file.
      3. If the checksum isn't the package's, downloads the file again a minute later, in case the
         publisher's servers don't all have the same file yet.
    It then starts the update workflow once for all changed packages. Their update is forced, so that a
    file that was replaced without a new version number gets a fix version.

    A download that fails is only a warning: the daily update run reports packages that stay broken.
    The same new file starts an update at most once a day, so that a failing update isn't repeated hourly.

    With -List it only lists the packages it would check.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, ParameterSetName = 'Check')] [string] $StateFile,
    [Parameter(Mandatory, ParameterSetName = 'Check')] [string] $Ref,
    [Parameter(ParameterSetName = 'Check')] [int] $RecheckSeconds = 60,
    [Parameter(Mandatory, ParameterSetName = 'List')] [switch] $List
)

$ErrorActionPreference = 'Stop'
$repoRoot  = Resolve-Path (Join-Path $PSScriptRoot '../..')
$userAgent = 'chocolatey-au'    # SourceForge answers browsers with a web page instead of the file

function Write-Summary([string] $Text) {
    Write-Host $Text
    if ($env:GITHUB_STEP_SUMMARY) { Add-Content $env:GITHUB_STEP_SUMMARY $Text }
}

function Get-Version([string] $PackageDir) {
    $nuspec = Get-ChildItem $PackageDir -Filter '*.nuspec' | Select-Object -First 1
    [regex]::Match((Get-Content $nuspec -Raw), '<version>\s*([^<\s]+)').Groups[1].Value
}

# Whether the URL belongs to one release: it has the whole version, or a UUID or ULID.
# When in doubt this says no, because checking a file too many does no harm.
function Test-ReleaseUrl([string] $Url, [string] $Version) {
    if ($Url -match '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}' -or $Url -cmatch '/[0-9A-HJKMNP-TV-Z]{26}\b') { return $true }

    $parts = @(($Version -replace '-.*') -split '\.')
    # A fourth part like 20261224 marks a fix version of the package, and isn't in the URL
    if ($parts.Count -eq 4 -and $parts[3] -match '^20\d{6}$') { $parts = $parts[0..2] }
    # 2.6.0.2 can be written as 2.6-2, and 2026.7.0 as 2026.07
    $pattern = '(?<!\d)0*' + [int] $parts[0]
    foreach ($part in ($parts | Select-Object -Skip 1)) {
        $pattern += if ([int] $part) { "[._-]0*$([int] $part)" } else { '(?:[._-]0+)?' }
    }
    [uri]::UnescapeDataString(([uri] $Url).PathAndQuery) -match "$pattern(?!\d)"
}

# The URLs in the package's install script that don't belong to one release, with their checksums
function Get-UnversionedDownload([IO.DirectoryInfo] $PackageDir) {
    $install = Get-ChildItem $PackageDir -Recurse -File | Where-Object Name -eq 'chocolateyInstall.ps1'
    if (!$install) { return }
    $script = Get-Content $install -Raw

    $found = 0
    foreach ($kind in @{ url = 'url'; checksum = 'checksum' }, @{ url = 'url64(?:bit)?'; checksum = 'checksum64' }) {
        $urls      = @([regex]::Matches($script, "(?im)^\s*\`$?$($kind.url)\s*=\s*['""](https?://[^'""]+)['""]") | ForEach-Object { $_.Groups[1].Value })
        $checksums = @([regex]::Matches($script, "(?im)^\s*\`$?$($kind.checksum)\s*=\s*['""]([0-9a-f]{64})['""]") | ForEach-Object { $_.Groups[1].Value.ToLower() })
        $found += $urls.Count
        for ($i = 0; $i -lt $urls.Count; $i++) {
            if (Test-ReleaseUrl $urls[$i] (Get-Version $PackageDir)) { continue }
            if ($urls.Count -ne $checksums.Count) { throw "could not match the URLs in its install script with SHA256 checksums" }
            @{ Url = $urls[$i]; Checksum = $checksums[$i] }
        }
    }

    # Packages that include the program don't download anything
    $included = Get-ChildItem $PackageDir -Recurse -File | Where-Object Extension -in '.exe', '.msi', '.zip', '.7z'
    if (!$found -and !$included) { throw 'could not find a download URL in its install script' }
}

# The date and size of the file on the server, or nothing if the server doesn't give a date
function Get-Signature([string] $Url) {
    $headers = curl --silent --show-error --fail --location --head --max-time 60 --retry 2 --user-agent $userAgent $Url
    if ($LASTEXITCODE -ne 0) { return }
    # With redirects there is a block of headers for each response: use the last one
    $last = @(($headers -join "`n") -split "`n\s*`n" | Where-Object { $_ -match '\S' })[-1]
    $date = [regex]::Match($last, '(?im)^last-modified:\s*(.+?)\s*$').Groups[1].Value
    $size = [regex]::Match($last, '(?im)^content-length:\s*(\d+)').Groups[1].Value
    if ($date) { "$date, $size bytes" }
}

function Get-DownloadHash([string] $Url) {
    $file = New-TemporaryFile
    try {
        curl --silent --show-error --fail --location --max-time 300 --retry 2 --user-agent $userAgent --output $file $Url
        if ($LASTEXITCODE -ne 0) { throw "curl exit code $LASTEXITCODE" }
        $start = [Text.Encoding]::ASCII.GetString([byte[]] (Get-Content $file -AsByteStream -TotalCount 100))
        if ($start -match '^\W*<|^\s*\{|^\s*$') { throw 'the server sent a web page or an error instead of the file' }
        (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    } finally { Remove-Item $file -Force }
}

$downloads = [ordered]@{}
foreach ($dir in Get-ChildItem (Join-Path $repoRoot 'automatic') -Directory | Where-Object { Test-Path (Join-Path $_ 'update.ps1') }) {
    try {
        $found = @(Get-UnversionedDownload $dir)
        if ($found) { $downloads[$dir.Name] = $found }
    } catch {
        Write-Host "::warning::Not checking $($dir.Name): $_"
        Write-Summary "- :warning: $($dir.Name): not checked: $_"
    }
}
if ($List) {
    foreach ($id in $downloads.Keys) { foreach ($download in $downloads[$id]) { "$id $($download.Url)" } }
    return
}

# files: the date, size and checksum of the file last seen at each URL
# requests: the changed files that an update was last started for, for each package
$state = if (Test-Path $StateFile) { Get-Content $StateFile -Raw | ConvertFrom-Json -AsHashtable } else { @{ files = @{}; requests = @{} } }
$before = $state | ConvertTo-Json -Depth 5
$changed = [ordered]@{}

foreach ($id in $downloads.Keys) {
    $newHashes = @()
    $failed = $false
    foreach ($download in $downloads[$id]) {
        $url = $download.Url
        try {
            $signature = Get-Signature $url
            $seen      = $state.files[$url]
            $same      = $signature -and $seen -and $seen.signature -eq $signature
            $hash      = if ($same) { $seen.hash } else { Get-DownloadHash $url }

            if ($hash -ne $download.Checksum -and !$same) {
                Write-Host "${id}: the file has changed; downloading it again in $RecheckSeconds seconds"
                Start-Sleep -Seconds $RecheckSeconds
                if ((Get-DownloadHash $url) -ne $hash) { throw 'two downloads gave different files' }
            }
        } catch {
            Write-Host "::warning::Could not check ${id}: $_"
            Write-Summary "- :warning: ${id}: could not check ${url}: $_"
            $failed = $true
            continue
        }

        if (!$same) { $state.files[$url] = @{ signature = $signature; hash = $hash } }
        if ($hash -ne $download.Checksum) { $newHashes += $hash }
        else { Write-Host "${id}: $url matches ($(if ($same) { 'same file as last time' } else { 'downloaded' }))" }
    }

    $request = $state.requests[$id]
    $new = $newHashes -join ' '
    if (!$new) {
        if (!$failed) { Write-Summary "- ${id}: OK" }
    } elseif ($request -and $request.hashes -eq $new -and ([datetime]::UtcNow - ([datetime] $request.at).ToUniversalTime()).TotalHours -lt 24) {
        Write-Summary "- :hourglass: ${id}: changed, and an update was already started at $($request.at)"
    } else {
        Write-Summary "- :arrows_counterclockwise: ${id}: the download has changed"
        $changed[$id] = $new
    }
}

if ($changed.Count) {
    # GitHub keeps only one waiting run in the update workflow's concurrency group, so starting one
    # while another waits would cancel that one, for example the push of a new package
    $workflow = "repos/$env:GITHUB_REPOSITORY/actions/workflows/update.yml"
    $runs = gh api "$workflow/runs?per_page=30" --jq '[.workflow_runs[] | select(.status != "completed")] | length'
    if ($LASTEXITCODE -ne 0) { throw 'Could not list the update runs' }

    if ([int] $runs) {
        Write-Summary "An update run is already active, so the update of $($changed.Keys -join ', ') waits for the next check."
    } else {
        $names = $changed.Keys -join ' '
        gh api -X POST "$workflow/dispatches" -f "ref=$Ref" -f "inputs[only_packages]=$names" -f "inputs[forced_packages]=$names"
        if ($LASTEXITCODE -ne 0) { throw "Could not start the update of $names" }
        Write-Summary "Started the update workflow for: $names"
        foreach ($id in $changed.Keys) { $state.requests[$id] = @{ hashes = $changed[$id]; at = [datetime]::UtcNow.ToString('u') } }
    }
}

$after = $state | ConvertTo-Json -Depth 5
if ($after -ne $before) {
    New-Item -ItemType Directory -Force (Split-Path $StateFile) | Out-Null
    Set-Content $StateFile $after
    if ($env:GITHUB_OUTPUT) { Add-Content $env:GITHUB_OUTPUT 'state_changed=true' }
}
