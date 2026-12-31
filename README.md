# UniParcel System with QR Integration - Web Prototype

JSP + Servlet + HTML prototype built from the project documents:

- `ADLY/S76094 UniParcel System with QR Integration SPMP.pdf` (technology, scope, modules)
- `ADLY/UniParcel_FYP1_Deliverables/UniParcel_SRS_v1.0.docx` (26 functional requirements, 7 non-functional requirements, 5 use cases matching the approved use case diagram)
- `ADLY/UniParcel_FYP1_Deliverables/UniParcel_SDD_v1.0.docx` (architecture, 12-table database, screen list)
- Figma wireframes `UniParcel Wireframes` (12 screens, UI-01 to UI-12)

## Quick start: one click

1. Double-click **`run-prototype.cmd`**.
2. Wait for `Prototype is running`. The login page opens by itself.
3. Sign in with `student1 / student123`, `staff1 / staff123` or `manager1 / manager123`.
4. Double-click **`stop-prototype.cmd`** when you are finished.

The launcher is safe to run again. It reuses the database, rebuilds the WAR only
when the source changed, and keeps everything it downloads in
`%LOCALAPPDATA%\UniParcelPrototype` so the project folder stays clean for GitHub.

What it needs:

- JDK 17 or newer (`JAVA_HOME` or on `PATH`)
- MySQL Server 8 installed (the Windows service may stay stopped; the launcher runs
  its own private instance on port 3307 with its own data folder)
- Internet on the first run only, to fetch Maven 3.9.16 and Tomcat 11 into the work
  folder

Options: `run-prototype.cmd -Reset` drops and reloads the demo data,
`run-prototype.cmd -HttpPort 8085` picks a different port.

## Tests and evidence

`tests/` holds automated checks written against the SRS acceptance criteria and a
screenshot script. See `tests/README.md` and `docs/EVIDENCE.md`.

## Stack

| Layer | Technology |
| --- | --- |
| Presentation | JSP pages, HTML5, CSS3 (custom `assets/css/app.css`), JavaScript (`assets/js/app.js`) |
| Controller | Java Servlet 6.1 (`@WebServlet` annotations, one servlet per use case area) |
| Business logic | Service classes with the rules from the SRS |
| Data access | DAO classes using JDBC prepared statements |
| Database | MySQL 8, database `UniParcelDB`, 12 tables (ERD from the SDD) |
| QR | ZXing for QR generation, jsQR for camera scanning |

## Requirements to run it

1. JDK 17 or newer (tested with JDK 24).
2. Apache Maven 3.9.x.
3. Apache Tomcat 10.1 or 11 (tested with Tomcat 11.0.30).
4. MySQL 8.0 (tested with MySQL 8.0.43).

## Setup

The one-click launcher above already does all of this. Use the manual steps only
when you want to deploy the WAR yourself.

### 1. Create the database

```powershell
# run from this folder
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS UniParcelDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE USER IF NOT EXISTS 'uniparcel'@'localhost' IDENTIFIED BY 'uniparcel'; GRANT ALL PRIVILEGES ON UniParcelDB.* TO 'uniparcel'@'localhost'; FLUSH PRIVILEGES;"
mysql -u uniparcel -p UniParcelDB < database\schema.sql
mysql -u uniparcel -p UniParcelDB < database\seed.sql
```

`database/schema.sql` creates the 12 tables from the SDD ERD. `database/seed.sql` loads demo accounts, parcels, an active collection QR, attendance, salary profiles, payroll history and announcements.

### 2. Point the app at your database

Edit `src/main/resources/db.properties` if your MySQL is not on port 3306 with user `uniparcel`:

```properties
db.url=jdbc:mysql://127.0.0.1:3306/UniParcelDB?sslMode=DISABLED
db.user=uniparcel
db.password=uniparcel
```

You can also override without editing the file:

```powershell
$env:UNIPARCEL_DB_URL="jdbc:mysql://127.0.0.1:3306/UniParcelDB?sslMode=DISABLED"
$env:UNIPARCEL_DB_USER="uniparcel"
$env:UNIPARCEL_DB_PASSWORD="uniparcel"
```

### 3. Build and deploy

```powershell
mvn clean package
copy target\uniparcel.war %CATALINA_HOME%\webapps\
%CATALINA_HOME%\bin\catalina.bat run
```

Open <http://localhost:8080/uniparcel/login>.

A plain HTML index of every page is also available at <http://localhost:8080/uniparcel/prototype-guide.html>.

## Demo accounts

| Role | Username | Password | What to try |
| --- | --- | --- | --- |
| Student | `student1` | `student123` | My Parcels, select two Ready parcels, generate one collection QR |
| Student | `student2` | `student123` | A second student with different parcels |
| Staff | `staff1` | `staff123` | Register a parcel, look up a location, scan and confirm a collection |
| Staff | `staff2` | `staff123` | Second counter account |
| Management | `manager1` | `manager123` | Inventory, attendance, payroll, announcements, reports, user accounts |

Demo collection code for staff: `COL-20261227-0042` (student1, two Ready parcels).

## Screen map (Figma wireframe to JSP page)

| Wireframe | JSP page | URL | Requirements |
| --- | --- | --- | --- |
| UI-01 Login | `login.jsp` | `/login` | FR-01, FR-02 |
| UI-02 Student Dashboard | `student/dashboard.jsp` | `/student/dashboard` | FR-07, FR-09, FR-23 |
| UI-03 Select Parcels for QR | `student/select.jsp` | `/student/select` | FR-09 |
| UI-04 Collection QR | `student/qr.jsp` | `/student/qr` | FR-09, FR-11 |
| UI-05 Staff Dashboard | `staff/dashboard.jsp` | `/staff/dashboard` | FR-06, FR-08, FR-14, FR-23 |
| UI-06 Staff QR Scan and Verify | `staff/scan.jsp` | `/staff/scan` | FR-10, FR-11 |
| UI-07 Management Dashboard | `management/dashboard.jsp` | `/management/dashboard` | FR-18, FR-24 to FR-26 |
| UI-08 Parcel Inventory | `management/inventory.jsp` | `/management/inventory` | FR-12, FR-13, FR-14 |
| UI-09 Staff Attendance | `management/attendance.jsp` | `/management/attendance` | FR-15 to FR-18 |
| UI-10 Payroll Management | `management/payroll.jsp` | `/management/payroll` | FR-19 to FR-21 |
| UI-11 Announcements | `management/announcements.jsp` | `/management/announcements` | FR-22, FR-23 |
| UI-12 Reports | `management/reports.jsp` | `/management/reports` | FR-24 to FR-26 |

Extra prototype pages: `/notices` (announcement feed for every role), `/account/password` (change password), `/management/payroll/salary` (salary profile editor), `/management/users` (user account management).

## Plain HTML copies (no server needed)

`static-demo/` holds a saved copy of every screen as a normal `.html` file, with the CSS and JavaScript beside it. Open `static-demo\index.html` in a browser to review the pages without Tomcat. Regenerate the copies with:

```powershell
# Tomcat must be running
powershell -ExecutionPolicy Bypass -File scripts\export-static-pages.ps1
```


## Implemented behaviour

**Account and Access (FR-01 to FR-05)**
- BCrypt password hashing, login, logout, change password.
- Role filter in `AuthFilter`: student, staff and management paths are separated, blocked pages redirect with a message.
- Management can create a user account and disable or enable an account.

**Parcel and QR Collection (FR-06 to FR-11)**
- Staff register a parcel with tracking number, courier, student and arrival date (status Arrived).
- Students see only their own parcels and can select Ready parcels.
- One QR code is generated for all selected parcels; the previous active QR expires.
- Staff scan the QR with the device camera (jsQR) or type the code, check the student and parcels, then confirm.
- Confirmation runs in one database transaction: transaction status becomes COMPLETED, the verifier is stored, and every selected parcel becomes COLLECTED.

**Parcel Inventory (FR-12 to FR-14)**
- Management creates and edits storage locations (code, zone, shelf, capacity, notes).
- Capacity is checked before a parcel is assigned, and a location that is full is rejected.
- Staff look up the storage location of a parcel by tracking number.

**Staff Attendance (FR-15 to FR-18)**
- Management records and edits attendance (present, late, absent, leave) with clock-in and clock-out times.
- Overtime is calculated automatically (hours above 8 per day, two decimals).
- Monthly summary with present, late, absent, leave and overtime totals.

**Payroll (FR-19 to FR-21)**
- Salary profile per staff member: base salary, overtime rate, allowance, effective date.
- Payroll draft uses salary details plus attendance overtime; net pay = basic + overtime + allowances - deductions.
- Payroll can be finalised, and finalised records are locked.

**Announcements and Reports (FR-22 to FR-26)**
- Management writes, publishes, saves as draft, edits and archives announcements for all users, students or staff.
- Students and staff see only announcements for their role.
- Parcel, attendance and payroll reports with a date range, on-screen preview and PDF export (OpenPDF).

## Known simplifications for FYP 1

- Payroll deductions use a prototype placeholder of 5% of basic salary. UniParcel management must confirm the real deduction rule (EPF, SOCSO and others) before FYP 2.
- Camera QR scanning needs a secure context. It works on `localhost` and over HTTPS. Staff can always type the collection code instead.
- No email or SMS notifications yet. Announcements are shown on the dashboard only.
- Report layout is a prototype. The final columns must be confirmed with UniParcel management.
- The project uses one JSP per screen and shared includes, so the pages stay easy to edit as HTML.

## Folder structure

```
UniParcel_Prototype
├─ run-prototype.cmd      # one-click launcher: build, database, Tomcat, browser
├─ stop-prototype.cmd     # stops Tomcat and the private MySQL instance
├─ pom.xml
├─ README.md
├─ database
│  ├─ schema.sql          # 12 tables from the SDD ERD
│  └─ seed.sql            # demo data and demo accounts
├─ docs
│  ├─ EVIDENCE.md         # FR status, screenshots, test results for supervisor
│  └─ evidence            # 14 screenshots of the running prototype
├─ tests
│  ├─ common.py           # shared login, SQL and result helpers
│  ├─ test_e2e.py         # happy-path checks
│  ├─ test_acceptance.py  # SRS acceptance criteria incl. rejected cases
│  └─ capture_screens.py  # regenerates docs/evidence
├─ scripts
│  ├─ run-prototype.ps1   # launcher logic used by run-prototype.cmd
│  ├─ stop-prototype.ps1  # stop logic used by stop-prototype.cmd
│  ├─ setup-database.ps1  # create DB + load schema and demo data
│  ├─ build-deploy.ps1    # mvn package + copy WAR to Tomcat + run
│  ├─ start-local-mysql.ps1   # private MySQL instance for machines without admin rights
│  └─ export-static-pages.ps1 # save every screen as plain HTML in static-demo
├─ static-demo            # 17 saved HTML screens + index.html (open index.html without a server)
└─ src/main
   ├─ java/my/unisza/uniparcel
   │  ├─ config            # Database helper (JDBC)
   │  ├─ dao               # data access classes
   │  ├─ model             # User bean
   │  ├─ service           # business rules
   │  ├─ util              # formatting helpers
   │  └─ web               # servlets, filters, JSP views
   ├─ resources/db.properties
   └─ webapp
      ├─ assets/css, assets/js
      ├─ prototype-guide.html
      └─ WEB-INF/views     # 18 JSP pages + shared includes
```
