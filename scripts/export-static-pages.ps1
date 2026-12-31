# Saves every prototype screen as a plain HTML file in static-demo\ so the pages can be
# opened without a running server (useful for the report and for offline review).
# Usage:  powershell -ExecutionPolicy Bypass -File scripts\export-static-pages.ps1
param(
    [string]$Base = "http://127.0.0.1:8080/uniparcel",
    [string]$OutDir = (Join-Path (Split-Path -Parent $PSScriptRoot) "static-demo")
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$tmp = $env:TEMP
New-Item -ItemType Directory -Force -Path "$OutDir\assets\css" | Out-Null
New-Item -ItemType Directory -Force -Path "$OutDir\assets\js" | Out-Null
Copy-Item -Force "$root\src\main\webapp\assets\css\app.css" "$OutDir\assets\css\app.css"
Copy-Item -Force "$root\src\main\webapp\assets\js\app.js" "$OutDir\assets\js\app.js"
Copy-Item -Force "$root\src\main\webapp\assets\js\jsQR.js" "$OutDir\assets\js\jsQR.js"

function Login-Role($user, $pass, $jarName) {
    $jar = Join-Path $tmp $jarName
    Remove-Item $jar -ErrorAction SilentlyContinue
    $code = curl.exe -s -m 30 -c $jar -o NUL -w "%{http_code}" -d "username=$user&password=$pass" "$Base/login"
    Write-Host "login $user -> $code"
    return $jar
}

function Save-Page($file, $url, $jarPath) {
    $path = Join-Path $OutDir $file
    $code = curl.exe -s -m 40 -b $jarPath -c $jarPath -o $path -w "%{http_code}" $url
    $size = 0
    if (Test-Path $path) { $size = (Get-Item $path).Length }
    if ($size -gt 10) {
        $html = [string](Get-Content $path -Raw)
        $html = $html.Replace('/uniparcel/assets/', 'assets/')
        Set-Content -Path $path -Value $html -Encoding UTF8
        Write-Host ("saved {0,-32} http={1} bytes={2}" -f $file, $code, $size)
    } else {
        Write-Host ("EMPTY {0,-32} http={1} bytes={2}" -f $file, $code, $size)
    }
}

# public login page (no session)
Save-Page 'login.html' "$Base/login" (Join-Path $tmp 'uniparcel-none.jar')

$student = Login-Role 'student1' 'student123' 'uniparcel-student.jar'
Save-Page 'student-dashboard.html' "$Base/student/dashboard" $student
Save-Page 'student-select-parcels.html' "$Base/student/select" $student
Save-Page 'student-collection-qr.html' "$Base/student/qr" $student
Save-Page 'notices.html' "$Base/notices" $student

$staff = Login-Role 'staff1' 'staff123' 'uniparcel-staff.jar'
Save-Page 'staff-dashboard.html' "$Base/staff/dashboard" $staff
Save-Page 'staff-register-parcel.html' "$Base/staff/parcels/new" $staff
Save-Page 'staff-location-lookup.html' "$Base/staff/lookup?tracking=UP-2401-0891" $staff
Save-Page 'staff-qr-scan-verify.html' "$Base/staff/scan?code=COL-20261227-0042" $staff

$mgmt = Login-Role 'manager1' 'manager123' 'uniparcel-mgmt.jar'
Save-Page 'management-dashboard.html' "$Base/management/dashboard" $mgmt
Save-Page 'management-inventory.html' "$Base/management/inventory" $mgmt
Save-Page 'management-attendance.html' "$Base/management/attendance" $mgmt
Save-Page 'management-payroll.html' "$Base/management/payroll" $mgmt
Save-Page 'management-salary.html' "$Base/management/payroll/salary" $mgmt
Save-Page 'management-announcements.html' "$Base/management/announcements" $mgmt
Save-Page 'management-reports.html' "$Base/management/reports?type=parcel" $mgmt
Save-Page 'management-users.html' "$Base/management/users" $mgmt

$index = @'
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><title>UniParcel Prototype - Static HTML pages</title>
<link rel="stylesheet" href="assets/css/app.css"></head>
<body class="auth-page"><div class="auth-wrap" style="max-width:820px;">
<div class="auth-header"><span class="brand"><span class="logo-mark">UP</span><span>UniParcel</span></span><span class="campus">Static HTML export</span></div>
<div class="login-card">
<h1>Static HTML export</h1>
<p class="subtitle">Each file is a copy of the live JSP page, saved so it can be opened without Tomcat.</p>
<h2 class="card-title mt-2">Student</h2>
<a class="pending-item" href="login.html"><div class="title">UI-01 Login</div></a>
<a class="pending-item" href="student-dashboard.html"><div class="title">UI-02 Student Dashboard</div></a>
<a class="pending-item" href="student-select-parcels.html"><div class="title">UI-03 Select Parcels for QR</div></a>
<a class="pending-item" href="student-collection-qr.html"><div class="title">UI-04 Collection QR</div></a>
<a class="pending-item" href="notices.html"><div class="title">Announcements</div></a>
<h2 class="card-title mt-3">Staff</h2>
<a class="pending-item" href="staff-dashboard.html"><div class="title">UI-05 Staff Dashboard</div></a>
<a class="pending-item" href="staff-register-parcel.html"><div class="title">Register Parcel</div></a>
<a class="pending-item" href="staff-location-lookup.html"><div class="title">Location Lookup</div></a>
<a class="pending-item" href="staff-qr-scan-verify.html"><div class="title">UI-06 Staff QR Scan and Verify</div></a>
<h2 class="card-title mt-3">Management</h2>
<a class="pending-item" href="management-dashboard.html"><div class="title">UI-07 Management Dashboard</div></a>
<a class="pending-item" href="management-inventory.html"><div class="title">UI-08 Parcel Inventory</div></a>
<a class="pending-item" href="management-attendance.html"><div class="title">UI-09 Staff Attendance</div></a>
<a class="pending-item" href="management-payroll.html"><div class="title">UI-10 Payroll Management</div></a>
<a class="pending-item" href="management-salary.html"><div class="title">Salary Details</div></a>
<a class="pending-item" href="management-announcements.html"><div class="title">UI-11 Announcements</div></a>
<a class="pending-item" href="management-reports.html"><div class="title">UI-12 Reports</div></a>
<a class="pending-item" href="management-users.html"><div class="title">User Accounts</div></a>
<div class="info-box mt-2">Forms and links are snapshots. Run the JSP version on Tomcat for the working prototype.</div>
</div></div></body></html>
'@
Set-Content -Path "$OutDir\index.html" -Value $index -Encoding UTF8
Write-Host "index.html written to $OutDir"
