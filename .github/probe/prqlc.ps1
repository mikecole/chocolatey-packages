Copy-Item "$PSScriptRoot\query.prql" .
Run 'version' { prqlc --version }
Run 'compile' { prqlc compile query.prql }
Run 'compile to file' { prqlc compile --target sql.postgres query.prql query.sql }
Get-Content query.sql | Write-Host
Run 'fmt' { prqlc fmt query.prql }
Get-Content query.prql | Write-Host
