# Starts a private MySQL 8 instance for the prototype when the Windows MySQL service
# cannot be started (no administrator rights). Data is kept in a local folder.
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\start-local-mysql.ps1
param(
    [string]$Mysqld = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe",
    [string]$MysqlClient = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe",
    [string]$DataDir = "$env:LOCALAPPDATA\UniParcelPrototype\mysql-data",
    [int]$Port = 3307
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $DataDir | Out-Null

if (-not (Test-Path (Join-Path $DataDir "mysql"))) {
    Write-Host "Initialising MySQL data folder in $DataDir ..."
    & $Mysqld --initialize-insecure --basedir="C:\Program Files\MySQL\MySQL Server 8.0" --datadir="$DataDir" --console
    if ($LASTEXITCODE -ne 0) { throw "MySQL initialisation failed." }
}

Write-Host "Starting MySQL on port $Port ..."
$proc = Start-Process -FilePath $Mysqld -WindowStyle Hidden -PassThru -ArgumentList @(
    '--basedir="C:\Program Files\MySQL\MySQL Server 8.0"',
    "--datadir=`"$DataDir`"",
    "--port=$Port",
    "--bind-address=127.0.0.1",
    "--mysqlx=0"
)
Start-Sleep -Seconds 5
Write-Host "MySQL PID $($proc.Id) is running on port $Port."

Write-Host ""
Write-Host "1) Create the database (run scripts\setup-database.ps1 with -Port $Port):"
Write-Host "   powershell -ExecutionPolicy Bypass -File scripts\setup-database.ps1 -Port $Port"
Write-Host ""
Write-Host "2) Start Tomcat with the prototype database:"
Write-Host "   set CATALINA_OPTS=-Duniparcel.db.url=jdbc:mysql://127.0.0.1:$Port/UniParcelDB?sslMode=DISABLED -Duniparcel.db.user=uniparcel -Duniparcel.db.password=uniparcel"
Write-Host "   catalina.bat run"
