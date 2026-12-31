# Starts Tomcat with the prototype database and prints the URLs to open.
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\start-prototype.ps1
param(
    [string]$CatalinaHome = $env:CATALINA_HOME,
    [string]$DbUrl = "jdbc:mysql://127.0.0.1:3306/UniParcelDB?sslMode=DISABLED",
    [string]$DbUser = "uniparcel",
    [string]$DbPassword = "uniparcel"
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot

if (-not $CatalinaHome) {
    $candidates = @(
        "C:\apache-tomcat-11",
        "C:\apache-tomcat-10.1",
        "$env:LOCALAPPDATA\apache-tomcat-11",
        "$env:TEMP\opencode\fyp_tools\apache-tomcat-11.0.30"
    )
    foreach ($c in $candidates) {
        if (Test-Path "$c\bin\catalina.bat") { $CatalinaHome = $c; break }
    }
}
if (-not $CatalinaHome -or -not (Test-Path "$CatalinaHome\bin\catalina.bat")) {
    Write-Host "Tomcat not found. Set CATALINA_HOME or pass -CatalinaHome 'C:\apache-tomcat-11'." -ForegroundColor Yellow
    exit 1
}

$war = "$root\target\uniparcel.war"
if (-not (Test-Path $war)) {
    Write-Host "Building the WAR..."
    Push-Location $root
    & mvn -q clean package
    Pop-Location
}
Copy-Item -Force $war "$CatalinaHome\webapps\uniparcel.war"

$env:CATALINA_HOME = $CatalinaHome
$env:CATALINA_BASE = $CatalinaHome
$env:CATALINA_OPTS = "-Duniparcel.db.url=$DbUrl -Duniparcel.db.user=$DbUser -Duniparcel.db.password=$DbPassword"

Write-Host "Starting Tomcat from $CatalinaHome"
Write-Host "Database: $DbUrl"
Write-Host ""
Write-Host "Login page      : http://localhost:8080/uniparcel/login"
Write-Host "Page index      : http://localhost:8080/uniparcel/prototype-guide.html"
Write-Host "Demo accounts   : student1/student123 | staff1/staff123 | manager1/manager123"
Write-Host ""
& "$CatalinaHome\bin\catalina.bat" run
