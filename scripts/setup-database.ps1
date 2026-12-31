# Creates the UniParcelDB database, the application user, and loads the schema and demo data.
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\setup-database.ps1
param(
    [string]$Mysql = "mysql",
    [string]$Host_ = "127.0.0.1",
    [int]$Port = 3306,
    [string]$RootUser = "root",
    [string]$RootPassword = "",
    [string]$AppUser = "uniparcel",
    [string]$AppPassword = "uniparcel"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$rootSql = "CREATE DATABASE IF NOT EXISTS UniParcelDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; " +
           "CREATE USER IF NOT EXISTS '$AppUser'@'localhost' IDENTIFIED BY '$AppPassword'; " +
           "CREATE USER IF NOT EXISTS '$AppUser'@'127.0.0.1' IDENTIFIED BY '$AppPassword'; " +
           "GRANT ALL PRIVILEGES ON UniParcelDB.* TO '$AppUser'@'localhost'; " +
           "GRANT ALL PRIVILEGES ON UniParcelDB.* TO '$AppUser'@'127.0.0.1'; " +
           "FLUSH PRIVILEGES;"

Write-Host "Creating database and user..."
if ($RootPassword) {
    & $Mysql -h $Host_ -P $Port -u $RootUser "-p$RootPassword" --execute=$rootSql
} else {
    & $Mysql -h $Host_ -P $Port -u $RootUser --execute=$rootSql
}
if ($LASTEXITCODE -ne 0) { throw "Database user creation failed." }

Write-Host "Loading schema..."
Get-Content "$root\database\schema.sql" -Raw | & $Mysql -h $Host_ -P $Port -u $AppUser "-p$AppPassword"
if ($LASTEXITCODE -ne 0) { throw "Schema import failed." }

Write-Host "Loading demo data..."
Get-Content "$root\database\seed.sql" -Raw | & $Mysql -h $Host_ -P $Port -u $AppUser "-p$AppPassword"
if ($LASTEXITCODE -ne 0) { throw "Seed import failed." }

Write-Host "Done. Update src\main\resources\db.properties if the port or user is different."
