# UniParcel prototype launcher.
# One command builds the WAR, starts a private MySQL instance, deploys to Tomcat
# and opens the login page. Safe to run again: finished steps are skipped.
#
# Usage:  scripts\run-prototype.cmd
#         powershell -ExecutionPolicy Bypass -File scripts\run-prototype.ps1 -Reset
param(
    [switch]$Reset,
    [int]$HttpPort = 0,
    [int]$DbPort = 3307
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$root = Split-Path -Parent $PSScriptRoot
$work = Join-Path $env:LOCALAPPDATA 'UniParcelPrototype'
$tools = Join-Path $work 'tools'
$logs = Join-Path $work 'logs'
$dataDir = Join-Path $work 'mysql-data'
$pidFile = Join-Path $work 'mysql.pid'
$tomcatHome = Join-Path $tools 'apache-tomcat-11'
$mavenHome = Join-Path $tools 'maven'
New-Item -ItemType Directory -Force -Path $work, $tools, $logs | Out-Null

$stepNo = 0
function Step([string]$text) {
    $script:stepNo++
    Write-Host ""
    Write-Host "[$script:stepNo] $text" -ForegroundColor Cyan
}
function Ok([string]$text) { Write-Host "    OK   $text" -ForegroundColor Green }
function Info([string]$text) { Write-Host "    ..   $text" -ForegroundColor DarkGray }
function Warn([string]$text) { Write-Host "    !    $text" -ForegroundColor Yellow }
function Die([string]$text) {
    Write-Host ""
    Write-Host "FAILED: $text" -ForegroundColor Red
    Write-Host "Logs and tools: $work" -ForegroundColor Yellow
    exit 1
}

function Download([string]$url, [string]$out) {
    Info "downloading $url"
    Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing -TimeoutSec 600
    if (-not (Test-Path $out) -or (Get-Item $out).Length -lt 1MB) { Die "download failed: $url" }
}

function Test-Port([int]$port) {
    try {
        $c = New-Object Net.Sockets.TcpClient
        $c.Connect('127.0.0.1', $port)
        $c.Close()
        return $true
    } catch { return $false }
}

Write-Host ""
Write-Host "  UniParcel prototype launcher" -ForegroundColor White
Write-Host "  project : $root" -ForegroundColor DarkGray
Write-Host "  workdir : $work" -ForegroundColor DarkGray

# ---------------------------------------------------------------- 1. Java
Step "Checking Java 17 or newer"
$javaExe = $null
$javaCandidates = @()
if ($env:JAVA_HOME) { $javaCandidates += (Join-Path $env:JAVA_HOME 'bin\java.exe') }
$onPath = Get-Command java.exe -ErrorAction SilentlyContinue
if ($onPath) { $javaCandidates += $onPath.Source }
$javaCandidates += @(
    'C:\Program Files\Java\jdk-24\bin\java.exe',
    'C:\Program Files\Java\jdk-21\bin\java.exe',
    'C:\Program Files\Java\jdk-17\bin\java.exe'
)
foreach ($c in $javaCandidates) {
    if ($c -and (Test-Path $c)) { $javaExe = $c; break }
}
if (-not $javaExe) {
    Die "Java not found. Install JDK 17 or newer from https://adoptium.net and run this file again."
}
$verText = (cmd /c "`"$javaExe`" -version 2>&1" | Out-String)
$verLine = ($verText -split "`r?`n" | Where-Object { $_ -match '\S' } | Select-Object -First 1)
if ($verText -match '"(\d+)') {
    $major = [int]$Matches[1]
    if ($major -lt 17) { Die "Java 17 or newer is required. Found: $verLine" }
}
$javaHome = Split-Path -Parent (Split-Path -Parent $javaExe)
Ok "java $($verLine.Trim()) at $javaExe"

# ---------------------------------------------------------------- 2. Maven
Step "Checking Maven"
$mvnCmd = $null
$mvnOnPath = Get-Command mvn.cmd -ErrorAction SilentlyContinue
if ($mvnOnPath) { $mvnCmd = $mvnOnPath.Source }
elseif (Test-Path (Join-Path $mavenHome 'bin\mvn.cmd')) { $mvnCmd = Join-Path $mavenHome 'bin\mvn.cmd' }
if (-not $mvnCmd) {
    Info "Maven not found, installing a local copy in $mavenHome"
    $mvnZip = Join-Path $tools 'maven.zip'
    Download 'https://dlcdn.apache.org/maven/maven-3/3.9.16/binaries/apache-maven-3.9.16-bin.zip' $mvnZip
    $extract = Join-Path $tools 'maven-extract'
    Remove-Item -Recurse -Force $extract -ErrorAction SilentlyContinue
    Expand-Archive -Path $mvnZip -DestinationPath $extract -Force
    $inner = Get-ChildItem $extract -Directory | Select-Object -First 1
    Remove-Item -Recurse -Force $mavenHome -ErrorAction SilentlyContinue
    Move-Item $inner.FullName $mavenHome
    $mvnCmd = Join-Path $mavenHome 'bin\mvn.cmd'
}
if (-not (Test-Path $mvnCmd)) { Die "Maven is not available at $mvnCmd" }
Ok "maven at $mvnCmd"

# ---------------------------------------------------------------- 3. Build
Step "Building the WAR"
$war = Join-Path $root 'target\uniparcel.war'
$src = Join-Path $root 'src'
$needsBuild = $Reset
if (Test-Path $war) {
    $warTime = (Get-Item $war).LastWriteTimeUtc
    $newest = Get-ChildItem $src -Recurse -File | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($newest -and $newest.LastWriteTimeUtc -gt $warTime) { $needsBuild = $true }
    if ((Get-Item (Join-Path $root 'pom.xml')).LastWriteTimeUtc -gt $warTime) { $needsBuild = $true }
}
if (-not (Test-Path $war)) { $needsBuild = $true }
if ($needsBuild) {
    Info "running mvn package"
    $env:JAVA_HOME = $javaHome
    Push-Location $root
    try {
        cmd /c "`"$mvnCmd`" -B -q package 2>&1" |
            Tee-Object -FilePath (Join-Path $logs 'maven.log') |
            ForEach-Object { Write-Host "        $_" -ForegroundColor DarkGray }
        if ($LASTEXITCODE -ne 0) { Die "mvn package failed. See $logs\maven.log" }
    } finally { Pop-Location }
    Ok "WAR rebuilt"
} else {
    Ok "WAR is up to date, build skipped"
}

# ---------------------------------------------------------------- 4. MySQL
Step "Starting the prototype database (MySQL on port $DbPort)"
$mysqld = $null
$mysqlCli = $null
$mysqlFlavor = 'mysql'
$mysqldCandidates = @()
foreach ($d in (Get-ChildItem 'C:\Program Files\MySQL' -Directory -ErrorAction SilentlyContinue)) {
    $mysqldCandidates += (Join-Path $d.FullName 'bin\mysqld.exe')
}
$mysqldCandidates += 'C:\Program Files\MariaDB 11.4\bin\mysqld.exe'
$mysqldCandidates += 'C:\xampp\mysql\bin\mysqld.exe'
foreach ($c in $mysqldCandidates) {
    if (-not $c -or -not (Test-Path $c)) { continue }
    $verText = cmd /c "`"$c`" --version 2>&1" | Out-String
    if ($verText -match 'MariaDB') {
        # MariaDB works but needs a different bootstrap tool; only use it if no MySQL exists
        if (-not $mysqld) {
            $mysqld = $c
            $mysqlFlavor = 'mariadb'
            $mysqlCli = Join-Path (Split-Path -Parent $c) 'mysql.exe'
        }
        continue
    }
    if ($verText -match 'Ver 8\.(0|4)') {
        $mysqld = $c
        $mysqlFlavor = 'mysql'
        $mysqlCli = Join-Path (Split-Path -Parent $c) 'mysql.exe'
        break
    }
}
if (-not $mysqld) {
    Die "MySQL 8 not found. Install MySQL Server 8.0 from https://dev.mysql.com/downloads/ and run this file again."
}
Ok "mysqld ($mysqlFlavor) at $mysqld"
$mysqlBase = Split-Path -Parent (Split-Path -Parent $mysqld)

$dbAlreadyUp = Test-Port $DbPort
if (-not $dbAlreadyUp) {
    if (-not (Test-Path (Join-Path $dataDir 'mysql'))) {
        Info "initialising a private data folder in $dataDir"
        Remove-Item -Recurse -Force $dataDir -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
        $initOut = Join-Path $logs 'mysql-init.log'
        $initArgs = @(
            '--no-defaults',
            '--initialize-insecure',
            "--basedir=`"$mysqlBase`"",
            "--datadir=`"$dataDir`"",
            '--console'
        )
        if ($mysqlFlavor -eq 'mariadb') {
            $installDb = Join-Path (Split-Path -Parent $mysqld) 'mysql_install_db.exe'
            if (-not (Test-Path $installDb)) { Die "MariaDB bootstrap tool not found near $mysqld" }
            $initProc = Start-Process -FilePath $installDb -ArgumentList @("--datadir=`"$dataDir`"") -NoNewWindow -Wait -PassThru `
                -RedirectStandardOutput $initOut -RedirectStandardError "$initOut.err"
        } else {
            $initProc = Start-Process -FilePath $mysqld -ArgumentList $initArgs -NoNewWindow -Wait -PassThru `
                -RedirectStandardOutput $initOut -RedirectStandardError "$initOut.err"
        }
        if ($initProc.ExitCode -ne 0) { Die "MySQL initialisation failed. See $initOut and $initOut.err" }
    }
    Info "starting mysqld on 127.0.0.1:$DbPort"
    $mysqldArgs = @(
        '--no-defaults',
        "--basedir=`"$mysqlBase`"",
        "--datadir=`"$dataDir`"",
        "--port=$DbPort",
        '--bind-address=127.0.0.1',
        '--mysqlx=OFF',
        "--log-error=`"$(Join-Path $logs 'mysql.log')`""
    )
    $proc = Start-Process -FilePath $mysqld -ArgumentList $mysqldArgs -WindowStyle Hidden -PassThru
    Set-Content -Path $pidFile -Value $proc.Id
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-Port $DbPort) { $ready = $true; break }
    }
    if (-not $ready) { Die "MySQL did not open port $DbPort. See $logs\mysql.log" }
    Ok "mysqld started, PID $($proc.Id)"
} else {
    Ok "MySQL already listening on port $DbPort, reusing it"
}

# ---------------------------------------------------------------- 5. Schema
Step "Preparing database UniParcelDB"
$env:MYSQL_PWD = ''
function RunMysql([string]$sql, [string]$user = 'root', [string]$password = '', [string]$db = '') {
    $sqlFile = Join-Path $logs 'query.sql'
    $outFile = Join-Path $logs 'query.out'
    Set-Content -Path $sqlFile -Value $sql -Encoding UTF8
    $oldPwd = $env:MYSQL_PWD
    $env:MYSQL_PWD = $password
    $dbArg = ''
    if ($db) { $dbArg = "-D $db" }
    try {
        cmd /c "`"$mysqlCli`" --protocol=TCP -h 127.0.0.1 -P$DbPort -u$user --default-character-set=utf8mb4 -N -B $dbArg < `"$sqlFile`" > `"$outFile`" 2>&1"
        $code = $LASTEXITCODE
        $out = @()
        if (Test-Path $outFile) { $out = @(Get-Content $outFile | Where-Object { $_ -match '\S' }) }
        return @{ Code = $code; Output = ($out -join ' ') }
    } finally { $env:MYSQL_PWD = $oldPwd }
}
$tableCount = -1
$r = RunMysql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='UniParcelDB';"
if ($r.Code -eq 0) { $tableCount = [int]($r.Output | Select-Object -Last 1) }
if ($Reset -and $tableCount -gt 0) {
    Info "dropping UniParcelDB (-Reset)"
    RunMysql "DROP DATABASE UniParcelDB;" | Out-Null
    $tableCount = 0
}
$setup = RunMysql "CREATE DATABASE IF NOT EXISTS UniParcelDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
          CREATE USER IF NOT EXISTS 'uniparcel'@'localhost' IDENTIFIED BY 'uniparcel';
          CREATE USER IF NOT EXISTS 'uniparcel'@'127.0.0.1' IDENTIFIED BY 'uniparcel';
          ALTER USER 'uniparcel'@'localhost' IDENTIFIED BY 'uniparcel';
          ALTER USER 'uniparcel'@'127.0.0.1' IDENTIFIED BY 'uniparcel';
          GRANT ALL PRIVILEGES ON UniParcelDB.* TO 'uniparcel'@'localhost';
          GRANT ALL PRIVILEGES ON UniParcelDB.* TO 'uniparcel'@'127.0.0.1';
          FLUSH PRIVILEGES;"
if ($setup.Code -ne 0) { Die "Could not create the database: $($setup.Output). See $logs\mysql.log" }

if ($tableCount -lt 12) {
    Info "loading database/schema.sql"
    $env:MYSQL_PWD = 'uniparcel'
    cmd /c "`"$mysqlCli`" --protocol=TCP -h 127.0.0.1 -P$DbPort -uuniparcel --default-character-set=utf8mb4 UniParcelDB < `"$root\database\schema.sql`""
    if ($LASTEXITCODE -ne 0) { Die "schema.sql failed" }
    $r = RunMysql "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='UniParcelDB';" 'uniparcel' 'uniparcel'
    if ($r.Code -eq 0) { $tableCount = [int]($r.Output | Select-Object -Last 1) }
    Ok "schema loaded ($tableCount tables)"
}

$userCount = -1
$u = RunMysql "SELECT COUNT(*) FROM user;" 'uniparcel' 'uniparcel' 'UniParcelDB'
if ($u.Code -eq 0) { $userCount = [int]($u.Output | Select-Object -Last 1) }
if ($userCount -le 0) {
    Info "loading demo data from database/seed.sql"
    $env:MYSQL_PWD = 'uniparcel'
    cmd /c "`"$mysqlCli`" --protocol=TCP -h 127.0.0.1 -P$DbPort -uuniparcel --default-character-set=utf8mb4 UniParcelDB < `"$root\database\seed.sql`""
    if ($LASTEXITCODE -ne 0) { Die "seed.sql failed. See $logs\mysql.log" }
    $u = RunMysql "SELECT COUNT(*) FROM user;" 'uniparcel' 'uniparcel' 'UniParcelDB'
    if ($u.Code -eq 0) { $userCount = [int]($u.Output | Select-Object -Last 1) }
    Ok "demo data loaded ($userCount accounts)"
} else {
    Ok "demo data already present ($userCount accounts, use -Reset to reload)"
}

# ---------------------------------------------------------------- 6. Tomcat
Step "Preparing Tomcat 11"
if (-not (Test-Path (Join-Path $tomcatHome 'bin\catalina.bat'))) {
    Info "installing Tomcat 11 into $tomcatHome"
    $zip = Join-Path $tools 'tomcat.zip'
    $urls = @(
        'https://dlcdn.apache.org/tomcat/tomcat-11/v11.0.30/bin/apache-tomcat-11.0.30-windows-x64.zip',
        'https://archive.apache.org/dist/tomcat/tomcat-11/v11.0.30/bin/apache-tomcat-11.0.30-windows-x64.zip'
    )
    $done = $false
    foreach ($u in $urls) {
        try { Download $u $zip; $done = $true; break } catch { Warn "mirror failed: $u" }
    }
    if (-not $done) { Die "Tomcat download failed. Check your internet connection." }
    $extract = Join-Path $tools 'tomcat-extract'
    Remove-Item -Recurse -Force $extract -ErrorAction SilentlyContinue
    Expand-Archive -Path $zip -DestinationPath $extract -Force
    $inner = Get-ChildItem $extract -Directory | Select-Object -First 1
    Remove-Item -Recurse -Force $tomcatHome -ErrorAction SilentlyContinue
    Move-Item $inner.FullName $tomcatHome
}
Ok "tomcat at $tomcatHome"

function Find-FreePort([int]$start, [int]$end) {
    for ($p = $start; $p -le $end; $p++) { if (-not (Test-Port $p)) { return $p } }
    return 0
}
function Set-TomcatPorts([string]$tomcatRoot, [int]$http, [int]$shutdown) {
    $f = Join-Path $tomcatRoot 'conf\server.xml'
    $xml = Get-Content $f -Raw
    $xml = [regex]::Replace($xml, '(<Server port=")\d+(")', "`${1}$shutdown`${2}")
    $xml = [regex]::Replace($xml, '(<Connector\b[^>]*?port=")\d+(")', "`${1}$http`${2}")
    Set-Content -Path $f -Value $xml -Encoding UTF8
}

$appUrl = "http://localhost:$HttpPort/uniparcel"

# Stop a previous instance of this prototype so the port and the WAR are clean
$stale = @(Get-CimInstance Win32_Process -Filter "Name = 'java.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -and $_.CommandLine -like "*$tomcatHome*" })
foreach ($p in $stale) { try { Stop-Process -Id $p.ProcessId -Force } catch { } }
if ($stale.Count -gt 0) {
    Info "stopped previous Tomcat instance"
    for ($i = 0; $i -lt 40 -and (Test-Port 8080); $i++) { Start-Sleep -Milliseconds 500 }
}

if ($HttpPort -le 0) {
    for ($i = 0; $i -lt 40 -and (Test-Port 8080); $i++) { Start-Sleep -Milliseconds 500 }
    $HttpPort = Find-FreePort 8080 8099
    if ($HttpPort -eq 0) { Die "No free HTTP port between 8080 and 8099." }
}

$shutdownPort = Find-FreePort 8005 8099
if ($shutdownPort -eq 0) { Die "No free shutdown port between 8005 and 8099." }
Set-TomcatPorts $tomcatHome $HttpPort $shutdownPort
$appUrl = "http://localhost:$HttpPort/uniparcel"
Ok "http port $HttpPort (shutdown port $shutdownPort)"

Copy-Item -Force $war (Join-Path $tomcatHome 'webapps\uniparcel.war')
Remove-Item -Recurse -Force (Join-Path $tomcatHome 'webapps\uniparcel') -ErrorAction SilentlyContinue

$env:CATALINA_HOME = $tomcatHome
$env:CATALINA_BASE = $tomcatHome
$env:JAVA_HOME = $javaHome

$startBat = Join-Path $work 'start-tomcat.bat'
$batLines = @(
    '@echo off',
    "set `"JAVA_HOME=$javaHome`"",
    "set `"CATALINA_HOME=$tomcatHome`"",
    "set `"CATALINA_BASE=$tomcatHome`"",
    "set `"CATALINA_OPTS=-Dfile.encoding=UTF-8 -Duniparcel.db.url=jdbc:mysql://127.0.0.1:$DbPort/UniParcelDB?sslMode=DISABLED -Duniparcel.db.user=uniparcel -Duniparcel.db.password=uniparcel`"",
    "set `"UNIPARCEL_DB_URL=jdbc:mysql://127.0.0.1:$DbPort/UniParcelDB?sslMode=DISABLED`"",
    'set "UNIPARCEL_DB_USER=uniparcel"',
    'set "UNIPARCEL_DB_PASSWORD=uniparcel"',
    "cd /d `"$tomcatHome\bin`"",
    "call `"$tomcatHome\bin\catalina.bat`" start"
)
Set-Content -Path $startBat -Value $batLines -Encoding ASCII

# ---------------------------------------------------------------- 7. Start
Step "Starting Tomcat"
# WMI keeps the server alive after this window closes
$created = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{
    CommandLine = "$env:ComSpec /c `"$startBat`""
}
if ($created.ReturnValue -ne 0) { Die "Could not start Tomcat (WMI return code $($created.ReturnValue))." }

$up = $false
$deadline = (Get-Date).AddSeconds(90)
while ((Get-Date) -lt $deadline) {
    if (Test-Port $HttpPort) {
        try {
            $r = Invoke-WebRequest -Uri "$appUrl/login" -UseBasicParsing -TimeoutSec 5
            if ($r.StatusCode -eq 200) { $up = $true; break }
        } catch { }
    }
    Start-Sleep -Milliseconds 500
}
if (-not $up) { Die "Tomcat did not answer on $appUrl/login. See $tomcatHome\logs\localhost.*.log" }
Ok "Tomcat is serving $appUrl"

Write-Host ""
Write-Host "  Prototype is running" -ForegroundColor Green
Write-Host ""
Write-Host "  Login page   : $appUrl/login"
Write-Host "  Page index   : $appUrl/prototype-guide.html"
Write-Host "  Database     : MySQL on 127.0.0.1:$DbPort, database UniParcelDB"
Write-Host ""
Write-Host "  Accounts     : student1/student123   staff1/staff123   manager1/manager123"
Write-Host "  Staff scan   : open /student/qr as a student, then scan or type that code"
Write-Host ""
Write-Host "  Stop with    : stop-prototype.cmd"
Write-Host "  Logs         : $tomcatHome\logs and $logs"
Write-Host ""
Start-Process $appUrl/login
Write-Host "  Browser opened. The server keeps running in the background." -ForegroundColor DarkGray
