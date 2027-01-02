$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    $install = @{
        "(^\s*[$]version\s*=\s*)('.*')" = "`${1}'$($Latest.InstallerVersion)'"
        "(^\s*[$]baseUrl\s*=\s*)('.*')" = "`${1}'$($Latest.BaseUrl)'"
    }
    foreach ($file in $Latest.Files.GetEnumerator()) {
        $install["(^\s*'$([regex]::Escape($file.Key))'\s*=\s*)('.*')"] = "`${1}'$($file.Value)'"
    }
    @{
        'tools\chocolateyInstall.ps1' = $install
        'supportassist.nuspec' = @{
            '(<dependency id="dotnet-10.0-desktopruntime" version=")[^"]*(")' = "`${1}$($Latest.DotNet)`${2}"
        }
    }
}

# The catalog that Dell's own installer reads, with the versions, paths and checksums
function Get-DellCatalog {
    $folder = Join-Path ([IO.Path]::GetTempPath()) "supportassist-$([guid]::NewGuid())"
    New-Item $folder -ItemType Directory | Out-Null
    try {
        $cab = Join-Path $folder 'catalog.cab'
        Invoke-WebRequest 'https://downloads.dell.com/serviceability/catalog/SupportAssistAgentCatalog.cab' -OutFile $cab -UseBasicParsing
        $signature = Get-AuthenticodeSignature $cab
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'O="?Dell') { throw "The catalog isn't signed by Dell: $($signature.Status), $($signature.SignerCertificate.Subject)" }
        expand.exe $cab '-F:*' $folder | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Can't unpack the catalog: exit code $LASTEXITCODE" }
        @{
            Products = [xml] (Get-Content (Join-Path $folder 'SupportAssistCatalog.xml') -Raw)
            Features = [xml] (Get-Content (Join-Path $folder 'SourceFeatureMapping.xml') -Raw)
        }
    } finally {
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function global:au_GetLatest {
    $catalog = Get-DellCatalog
    $pattern = '^(serviceability/Catalog/x64/(\d+\.\d+\.\d+\.\d+))/SupportAssist_x64\.msi$'

    # The same version can be listed more than once, for different updates; the full installation has .NET with it
    $product = $catalog.Products.SelectNodes('//Product[ID="SupportAssistConsumer"]') |
        Where-Object { $_.DownloadPathURL -match $pattern -and $_.SelectSingleNode('DependentProducts/DependentProduct[Description=".NET"]') } |
        Sort-Object { [version] ($_.DownloadPathURL -replace $pattern, '$2') } -Descending | Select-Object -First 1
    if (!$product) { throw 'No 64-bit version in the catalog' }
    $folder  = $product.DownloadPathURL -replace $pattern, '$1'
    $version = $product.DownloadPathURL -replace $pattern, '$2'

    $dotNet = $product.SelectSingleNode('DependentProducts/DependentProduct[Description=".NET"]/Version').InnerText.Trim()
    if ($dotNet -notmatch '^10\.0\.\d+$') { throw "SupportAssist $version needs .NET $dotNet; change the package's dependency" }

    # The features that Dell installs by default, which the install script must have too
    $features = @($catalog.Features.SelectNodes('//Source[@Name="Dell"]/Feature[@Preference="true"]') | ForEach-Object { $_.Name } | Sort-Object)
    $script   = @([regex]::Matches((Get-Content "$PSScriptRoot\tools\chocolateyInstall.ps1" -Raw), "'(\w+)\.cab'") | ForEach-Object { $_.Groups[1].Value } | Sort-Object)
    if (($features -join ',') -ne ($script -join ',')) { throw "Dell installs $($features -join ','), but the package has $($script -join ',')" }

    $files = @{ 'SupportAssist_x64.msi' = $product.DownloadFilehash.Trim().ToLower() }
    foreach ($feature in $features) {
        $cab = $product.SelectSingleNode("CabFiles/CabFile[Name='$feature']")
        if (!$cab -or $cab.DownloadPathURL -ne "$folder/$feature.cab") { throw "Unexpected path for $feature.cab: $($cab.DownloadPathURL)" }
        $files["$feature.cab"] = $cab.DownloadFilehash.Trim().ToLower()
    }
    foreach ($file in $files.GetEnumerator()) { if ($file.Value -notmatch '^[0-9a-f]{64}$') { throw "No checksum for $($file.Key)" } }

    @{ Version = $version; InstallerVersion = $version; BaseUrl = "https://downloads.dell.com/$folder"; Files = $files; DotNet = $dotNet }
}

# There is no URL32 or URL64: the package needs eight files, and the catalog has their checksums
update -ChecksumFor none -NoCheckUrl
