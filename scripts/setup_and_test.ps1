# Setup and Test Script for CRM Project
# Run this script from the project root (C:\Users\Amirhaf76\storage\Programming\crm)

$InstanceName = "(localdb)\MSSQLLocalDB"
$DatabaseName = "crm"
$RootDir = Get-Location

Write-Host "Checking for SQL LocalDB instance: $InstanceName" -ForegroundColor Cyan

# 1. Initialize and Start SQL LocalDB Instance
$info = sqllocaldb info $InstanceName 2>$null
if ($null -eq $info -or $info -match "not found") {
    Write-Host "Instance $InstanceName does not exist. Creating..." -ForegroundColor Yellow
    sqllocaldb create $InstanceName
}

Write-Host "Starting instance: $InstanceName" -ForegroundColor Cyan
sqllocaldb start $InstanceName

# 2. Ensure the 'crm' database exists
Write-Host "Ensuring database '$DatabaseName' exists..." -ForegroundColor Cyan
$dbCheck = sqlcmd -S $InstanceName -E -Q "SELECT name FROM sys.databases WHERE name = '$DatabaseName'" 2>$null
if ($LAST_EXIT_CODE -ne 0) {
    Write-Host "Database $DatabaseName not found. Creating..." -ForegroundColor Yellow
    sqlcmd -S $InstanceName -E -Q "CREATE DATABASE [$DatabaseName]"
}

# 3. Apply the Schema
Write-Host "Applying migration scripts..." -ForegroundColor Cyan
if (Get-Command sqlcmd -ErrorAction SilentlyContinue) {
    # Added -d $DatabaseName to ensure it runs against the correct DB
    sqlcmd -S $InstanceName -E -d $DatabaseName -i "scripts\migrate.sql"
} else {
    Write-Error "sqlcmd not found. Please ensure it is installed and in your PATH."
    exit 1
}

# 4. Inject Sample Data
Write-Host "Injecting sample data..." -ForegroundColor Cyan
if (Get-Command sqlcmd -ErrorAction SilentlyContinue) {
    # Added -d $DatabaseName to ensure it runs against the correct DB
    sqlcmd -S $InstanceName -E -d $DatabaseName -i "scripts\sample_data.sql"
} else {
    Write-Error "sqlcmd not found. Please ensure it is installed and in your PATH."
    exit 1
}

# 5. Run the Tests
Write-Host "Running dotnet tests..." -ForegroundColor Cyan
dotnet test tests/CRM.Tests.csproj

Write-Host "Testing complete!" -ForegroundColor Green
