param()

# Default connection settings (edit if needed)
$DbHost = 'localhost'
$DbPort = 5432
$DbName = 'insurance'
$DbUser = 'postgres'
$DbPass = 'admin'

$SourceDir = Join-Path $env:USERPROFILE 'Desktop\etl_sources'

if (-not (Test-Path $SourceDir)) {
    Write-Host "Source folder not found: $SourceDir" -ForegroundColor Yellow
    exit 1
}

# Ensure psql is available
$psql = 'psql'
try {
    & $psql --version > $null 2>&1
} catch {
    Write-Host "psql not found in PATH. Install Postgres client or add psql to PATH." -ForegroundColor Red
    exit 1
}

# Set PGPASSWORD for non-interactive auth
$env:PGPASSWORD = $DbPass

# Ensure database exists; connect to postgres database to check/create
Write-Host "Checking for database $DbName..."
$sqlCheck = 'SELECT 1 FROM pg_database WHERE datname="{0}"' -f $DbName
$exists = & $psql -h $DbHost -p $DbPort -U $DbUser -tAc $sqlCheck
if ($exists.Trim() -ne '1') {
    Write-Host "Database $DbName not found - creating..."
    $sqlCreate = 'CREATE DATABASE "{0}"' -f $DbName
    & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -c $sqlCreate
} else {
    Write-Host "Database exists."
}

Write-Host "Applying schema..."
& $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -f "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\..\sql\schema_staging.sql"

Write-Host "Loading CSVs into staging using \copy (client-side)..."
$files = @{ 
    'policy_holders.csv' = 'staging.policy_holder';
    'policies.csv' = 'staging.policy';
    'drivers.csv' = 'staging.driver';
    'claims.csv' = 'staging.claim'
}

foreach ($k in $files.Keys) {
    $path = Join-Path $SourceDir $k
    if (-not (Test-Path $path)) {
        Write-Host "Warning: $k not found in $SourceDir" -ForegroundColor Yellow
        continue
    }
    $table = $files[$k]
    $copyCmd = "\\copy $table FROM '$path' CSV HEADER"
    Write-Host "Running: psql -c \"$copyCmd\""
    & $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -c $copyCmd
}

Write-Host "Running transforms to load warehouse..."
& $psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -f "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\..\sql\transform.sql"

Write-Host "ETL completed."
