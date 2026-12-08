# Builds the database from the Excel file and exports the answers to results\.
# Run from the repo root:
#   powershell -ExecutionPolicy Bypass -File etl\run_all.ps1
# Needs python with openpyxl, and psql on the PATH (or its folder in $env:PG_BIN).
# The database must already exist (createdb pharma).
param(
    [string]$Database = "pharma",
    [switch]$SkipExtract
)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

$psql = "psql"
if ($env:PG_BIN) { $psql = Join-Path $env:PG_BIN "psql" }
$env:PGCLIENTENCODING = "UTF8"
$env:PGOPTIONS = "--client-min-messages=warning"

if (-not $SkipExtract) {
    python etl\01_excel_to_csv.py
    if ($LASTEXITCODE -ne 0) { throw "excel export failed" }
}

$scripts = @(
    "sql\01_raw_load.sql",
    "sql\02_reference.sql",
    "sql\03_staging.sql",
    "sql\04_core_star_schema.sql",
    "sql\05_analytics_base.sql"
)
$scripts += Get-ChildItem "sql\questions\q*.sql" | Sort-Object Name | ForEach-Object { $_.FullName }
$scripts += "sql\06_data_quality_report.sql"

foreach ($file in $scripts) {
    Write-Host "--- $file"
    & $psql -d $Database -X -v ON_ERROR_STOP=1 -P pager=off -f $file
    if ($LASTEXITCODE -ne 0) { throw "failed: $file" }
}

# one csv per question
New-Item -ItemType Directory -Force "results" | Out-Null
$views = & $psql -d $Database -X -A -t -c "select table_name from information_schema.views where table_schema = 'analytics' and table_name not like 'v\_%' order by 1"
foreach ($v in $views) {
    $v = $v.Trim()
    if ($v) {
        & $psql -d $Database -X -q -c "\copy (select * from analytics.$v order by 1, 2, 3) to 'results/$v.csv' with (format csv, header true, encoding 'UTF8')"
    }
}
