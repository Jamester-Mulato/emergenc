param(
  [int]$Port = 55432,
  [string]$Database = 'emergenc_test'
)

$ErrorActionPreference = 'Stop'

$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$PgBin = 'C:\Program Files\PostgreSQL\18\bin'
$Bootstrap = Join-Path $Root 'supabase\tests\00_bootstrap.sql'
$Migrations = Join-Path $Root 'supabase\migrations'
$Seed = Join-Path $Root 'supabase\seed.sql'
$Tests = Join-Path $Root 'supabase\tests'

function Invoke-SqlFile([string]$Path) {
  Write-Host "==> $Path"
  & (Join-Path $PgBin 'psql.exe') `
    -h 127.0.0.1 -p $Port -U postgres -d $Database `
    -v ON_ERROR_STOP=1 -q -f $Path
  if ($LASTEXITCODE -ne 0) {
    throw "SQL failed: $Path"
  }
}

& (Join-Path $PgBin 'pg_isready.exe') -h 127.0.0.1 -p $Port -U postgres -d postgres -q
if ($LASTEXITCODE -ne 0) {
  & powershell -File (Join-Path $PSScriptRoot 'local.ps1') -Action start
  if ($LASTEXITCODE -ne 0) {
    throw "Postgres is not running on port $Port. Start it with tools/pg/local.ps1 -Action start"
  }
}

Write-Host "==> Recreating $Database"
& (Join-Path $PgBin 'psql.exe') `
  -h 127.0.0.1 -p $Port -U postgres -d postgres `
  -v ON_ERROR_STOP=1 -q `
  -c "drop database if exists $Database with (force);" `
  -c "create database $Database;"
if ($LASTEXITCODE -ne 0) { throw 'Could not recreate the test database.' }

Invoke-SqlFile $Bootstrap

Get-ChildItem -Path $Migrations -Filter '*.sql' |
  Sort-Object Name |
  ForEach-Object { Invoke-SqlFile $_.FullName }

if (Test-Path $Seed) {
  $seedTest = Join-Path $Tests '70_seed.sql'
  Get-ChildItem -Path $Tests -Filter '*.sql' |
    Where-Object { $_.Name -ne '00_bootstrap.sql' -and $_.Name -ne '70_seed.sql' } |
    Sort-Object Name |
    ForEach-Object { Invoke-SqlFile $_.FullName }

  Invoke-SqlFile $Seed
  if (Test-Path $seedTest) {
    Invoke-SqlFile $seedTest
  }
} else {
  Get-ChildItem -Path $Tests -Filter '*.sql' |
    Where-Object { $_.Name -ne '00_bootstrap.sql' } |
    Sort-Object Name |
    ForEach-Object { Invoke-SqlFile $_.FullName }
}

Write-Host 'All backend tests passed.'
