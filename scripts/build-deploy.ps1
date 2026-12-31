# Builds the WAR, copies it into Tomcat and starts the server.
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\build-deploy.ps1
param(
    [string]$CatalinaHome = $env:CATALINA_HOME,
    [string]$Maven = "mvn"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

if (-not $CatalinaHome) {
    Write-Host "CATALINA_HOME is not set. Pass it as -CatalinaHome 'C:\apache-tomcat-11'." -ForegroundColor Yellow
    exit 1
}

Push-Location $root
Write-Host "Building WAR..."
& $Maven -q clean package
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "Maven build failed." }
Pop-Location

Write-Host "Deploying to Tomcat..."
Copy-Item -Force "$root\target\uniparcel.war" "$CatalinaHome\webapps\uniparcel.war"

$env:CATALINA_HOME = $CatalinaHome
$env:CATALINA_BASE = $CatalinaHome
& "$CatalinaHome\bin\catalina.bat" run
