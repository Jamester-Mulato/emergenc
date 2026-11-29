param(
  [ValidateSet('init', 'start', 'stop', 'reset', 'status')]
  [string]$Action = 'status',
  [int]$Port = 55432
)

$ErrorActionPreference = 'Stop'

$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$PgBin = 'C:\Program Files\PostgreSQL\18\bin'
$DataDir = Join-Path $Root '.tmp\pgdata'
$LogFile = Join-Path $Root '.tmp\pg.log'
$TestDb = 'emergenc_test'

function Invoke-Pg($Exe, [string[]]$Arguments) {
  & (Join-Path $PgBin $Exe) @Arguments
  if ($LASTEXITCODE -ne 0) {
    throw "$Exe failed with exit code $LASTEXITCODE"
  }
}

function Test-Server {
  & (Join-Path $PgBin 'pg_isready.exe') -h 127.0.0.1 -p $Port -U postgres -d postgres -q
  return $LASTEXITCODE -eq 0
}

switch ($Action) {
  'init' {
    New-Item -ItemType Directory -Force -Path (Join-Path $Root '.tmp') | Out-Null
    if (-not (Test-Path (Join-Path $DataDir 'PG_VERSION'))) {
      Invoke-Pg 'initdb.exe' @(
        '-D', $DataDir,
        '-U', 'postgres',
        '--auth=trust',
        '--encoding=UTF8',
        '--no-locale'
      )
    }

    $conf = Join-Path $DataDir 'postgresql.conf'
    $content = Get-Content $conf -Raw
    if ($content -notmatch '(?m)^port\s*=') {
      Add-Content -Path $conf -Value "`nport = $Port"
    }
    if ($content -notmatch '(?m)^listen_addresses\s*=') {
      Add-Content -Path $conf -Value "listen_addresses = '127.0.0.1'"
    }

    Write-Host "Local cluster initialised at $DataDir (port $Port)."
  }

  'start' {
    if (-not (Test-Path (Join-Path $DataDir 'PG_VERSION'))) {
      throw "Cluster not initialised. Run: powershell -File tools/pg/local.ps1 -Action init"
    }
    if (Test-Server) {
      Write-Host "Postgres already running on port $Port."
      break
    }
    Invoke-Pg 'pg_ctl.exe' @(
      '-D', $DataDir,
      '-o', "-p $Port",
      '-l', $LogFile,
      'start'
    )
    Start-Sleep -Seconds 1
    if (-not (Test-Server)) { throw "Postgres failed to start. See $LogFile" }
    Write-Host "Postgres running on 127.0.0.1:$Port."
  }

  'stop' {
    if (Test-Server) {
      Invoke-Pg 'pg_ctl.exe' @('-D', $DataDir, '-m', 'fast', 'stop')
    }
    Write-Host 'Postgres stopped.'
  }

  'reset' {
    if (-not (Test-Server)) { throw "Postgres is not running on port $Port." }
    Invoke-Pg 'psql.exe' @(
      '-h', '127.0.0.1', '-p', "$Port", '-U', 'postgres', '-d', 'postgres',
      '-v', 'ON_ERROR_STOP=1',
      '-c', "drop database if exists $TestDb with (force);",
      '-c', "create database $TestDb;"
    )
    Write-Host "Database $TestDb recreated."
  }

  'status' {
    if (Test-Server) {
      Write-Host "Postgres is running on 127.0.0.1:$Port."
    } else {
      Write-Host "Postgres is not running on 127.0.0.1:$Port."
    }
  }
}
