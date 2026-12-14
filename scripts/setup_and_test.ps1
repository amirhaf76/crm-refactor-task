# Setup and Test Script for CRM Project
# Run this script from the project root (C:\Users\Amirhaf76\storage\Programming\crm)

$InstanceName = "(localdb)\MSSQLLocalDB"
$RootDir = Get-Location

Write-Host "Checking for SQL LocalDB instance: $InstanceName" -ForegroundColor Cyan

# 1. Initialize and Start SQL LocalDB Instance
# Check if instance exists
$info = sqllocaldb info $InstanceName 2>$null
if ($null -eq $info -or $info -match "not found") {
    Write-Host "Instance $InstanceName does not exist. Creating..." -ForegroundColor Yellow
    sqllocaldb create $InstanceName
}

Write-Host "Starting instance: $InstanceName" -ForegroundColor Cyan
sqllocaldb start $InstanceName

# 2. Apply the Schema
Write-Host "Applying migration scripts..." -ForegroundColor Cyan
if (Get-Command sqlcmd -ErrorAction SilentlyContinue) {
    # Using -S with the full (localdb)\MSSQLLocalDB string and -E for Trusted Connection
    # Paths are relative to the project root
    sqlcmd -S $InstanceName -E -i "scripts\migrate.sql"
} else {
    Write-Error "sqlcmd not found. Please ensure it is installed and in your PATH."
    exit 1
}

# 3. Inject Sample Data
Write-Host "Injecting sample data..." -ForegroundColor Cyan
if (Get-Command sqlcmd -ErrorAction SilentlyContinue) {
    sqlcmd -S $InstanceName -E -i "scripts\sample_data.sql"
} else {
    Write-Error "sqlcmd not found. Please ensure it is installed and in your PATH."
    exit 1
}

# 4. Run the Tests
Write-Host "Running dotnet tests..." -ForegroundColor Cyan
dotnet test tests/CRM.Tests.csproj

Write-Host "Testing complete!" -ForegroundColor Green
