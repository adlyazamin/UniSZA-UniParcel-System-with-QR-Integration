# Stops the prototype: Tomcat and the private MySQL instance started by run-prototype.
param(
    [int]$DbPort = 3307,
    [int]$HttpPort = 8080
)

$work = Join-Path $env:LOCALAPPDATA 'UniParcelPrototype'
$stopFile = Join-Path $work 'tomcat.pid'
$mysqlPidFile = Join-Path $work 'mysql.pid'

function Test-Port([int]$port) {
    try {
        $c = New-Object Net.Sockets.TcpClient
        $c.Connect('127.0.0.1', $port)
        $c.Close()
        return $true
    } catch { return $false }
}

# Tomcat: find the java process running the prototype Tomcat
$tomcatHome = Join-Path $work 'tools\apache-tomcat-11'
$killed = 0
Get-CimInstance Win32_Process -Filter "Name = 'java.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -and $_.CommandLine -like "*$tomcatHome*" } |
    ForEach-Object {
        try { Stop-Process -Id $_.ProcessId -Force; $killed++ } catch { }
    }
if ($killed -gt 0) { Write-Host "Stopped Tomcat ($killed process)." -ForegroundColor Green }
else { Write-Host "Tomcat was not running." -ForegroundColor DarkGray }

# MySQL: stop the process we started, then any mysqld on the prototype port
if (Test-Path $mysqlPidFile) {
    $mysqlPid = [int](Get-Content $mysqlPidFile -First 1)
    $p = Get-Process -Id $mysqlPid -ErrorAction SilentlyContinue
    if ($p) {
        Stop-Process -Id $mysqlPid -Force
        Write-Host "Stopped prototype MySQL, PID $mysqlPid." -ForegroundColor Green
    }
    Remove-Item $mysqlPidFile -ErrorAction SilentlyContinue
}

Get-CimInstance Win32_Process -Filter "Name = 'mysqld.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -and $_.CommandLine -like "*--port=$DbPort*" } |
    ForEach-Object {
        try { Stop-Process -Id $_.ProcessId -Force; Write-Host "Stopped mysqld PID $($_.ProcessId)." -ForegroundColor Green } catch { }
    }

Start-Sleep -Milliseconds 500
if (Test-Port $DbPort) { Write-Host "Port $DbPort is still open (another MySQL may use it)." -ForegroundColor Yellow }
else { Write-Host "Database port $DbPort is closed." -ForegroundColor Green }
