# UniParcel Prototype - Progress Evidence

Project: UniParcel System with QR Integration (FYP 1, S76094)
Evidence date: 31 December 2026
Prototype folder: `UniParcel_Prototype`
Documents used: `interim2/S76094_SRS.pdf` (FR-001 to FR-026, NFR-001 to NFR-007), `interim2/S76094_SDD.pdf`

## How the evidence was produced

1. Double-click `run-prototype.cmd`. It builds the WAR, starts a private MySQL 8
   instance, deploys to Tomcat 11 and opens the login page.
2. The functional checks run as real HTTP sessions against the running system, with
   the same accounts a lecturer or supervisor would use.
3. Screenshots are captured from a headless Edge browser, so the UI evidence matches
   the running build.

Reproduce:

```powershell
run-prototype.cmd -Reset
python tests\test_e2e.py
python tests\test_acceptance.py
python tests\capture_screens.py
```

Result on the day: `test_e2e.py` 31/31 checks passed, `test_acceptance.py` 31/31
checks passed, 14 screens captured.

## Functional requirement status

| FR | Requirement (short) | Evidence | Status |
| --- | --- | --- | --- |
| FR-001 | Login with valid credentials | `01-login.png`, `02-student-dashboard.png`, test FR-001 (4 checks) | Implemented |
| FR-002 | Role-based access | test FR-002 (student blocked from management, management blocked from student) | Implemented |
| FR-003 | Change password with BCrypt | test FR-003 (wrong current password, short password) | Implemented |
| FR-004 | Logout and session expiry | test FR-004 (logout redirect, session closed) | Implemented |
| FR-005 | Manage accounts | `14-user-accounts.png`, test FR-005 (duplicate, create, position rule, disabled login) | Implemented |
| FR-006 | Register incoming parcel | `05-staff-dashboard.png`, test FR-006 (duplicate tracking, missing fields) | Implemented |
| FR-007 | Parcel list per role | `02-student-dashboard.png`, test FR-007 | Implemented |
| FR-008 | Valid parcel status changes | test FR-008 (collected cannot return to Ready, value unchanged) | Implemented |
| FR-009 | One collection QR for selected Ready parcels | `03-student-select-parcels.png`, `04-collection-qr.png`, test FR-009 (5 checks incl. PNG) | Implemented |
| FR-010 | Scan QR, verify student and parcels | `06-staff-scan-verify.png`, test FR-010 (4 checks incl. invalid code, checkbox gate) | Implemented |
| FR-011 | Confirm collection in one transaction | `07-staff-collection-confirmed.png`, test FR-011 (success, code reuse blocked) | Implemented |
| FR-012 | Storage locations | `09-parcel-inventory.png`, test FR-012 (duplicate code, zero capacity) | Implemented |
| FR-013 | Assign parcel only with free capacity | test FR-013 (full location rejected, parcel not moved) | Implemented |
| FR-014 | Parcel location lookup | test FR-014 (unknown tracking, known tracking) | Implemented |
| FR-015 | Record attendance | `10-staff-attendance.png`, test FR-015 (clock-out before clock-in) | Implemented |
| FR-016 | Edit attendance, keep original on error | `10-staff-attendance.png`, edit form on the same screen | Implemented |
| FR-017 | Overtime calculation | test FR-017 (11 hour day = 3.00 hours) | Implemented |
| FR-018 | Monthly attendance summary | `10-staff-attendance.png` | Implemented |
| FR-019 | Salary profile | `11-payroll.png`, test FR-019 (negative salary rejected) | Implemented |
| FR-020 | Payroll draft from salary + overtime | `11-payroll.png`, test FR-020 (draft generated, missing data listed) | Implemented |
| FR-021 | Finalise and lock payroll | test FR-021 (finalised, regeneration blocked) | Implemented |
| FR-022 | Publish or draft announcements | `13-announcements.png`, test FR-022 (empty rejected) | Implemented |
| FR-023 | Announcements on dashboards by role | test FR-023 (draft stored, draft hidden from student) | Implemented |
| FR-024 | Parcel and collection report + PDF | `12-reports-parcel.png`, test FR-024 (preview, PDF export, date range) | Implemented |
| FR-025 | Attendance report + PDF | test FR-025 (date range error), same report screen | Implemented |
| FR-026 | Payroll report + PDF | test FR-026 (date range error), same report screen | Implemented |

## Non-functional requirements - current position

| NFR | Requirement | Position |
| --- | --- | --- |
| NFR-001 | 9 of 10 page loads under 3 seconds | Not yet measured. Planned test PT-01 needs the 200 parcel / 50 staff data set. |
| NFR-002 | QR within 2 s, scan result within 3 s | Not yet measured on 4G/Wi-Fi. QR generation is local and sub-second on localhost. |
| NFR-003 | BCrypt hashes only, server-side role checks | Met: `user.PasswordHash` stores BCrypt, `AuthFilter` enforces roles on the server. |
| NFR-004 | 100% out-of-role requests blocked | Covered by the FR-002 checks for student and staff. |
| NFR-005 to NFR-007 | Usability, compatibility, maintainability | To be evidenced in the final report. |

## Screenshots

All files are in `docs/evidence`.

| File | Screen |
| --- | --- |
| `01-login.png` | Login |
| `02-student-dashboard.png` | Student dashboard, parcels, announcements |
| `03-student-select-parcels.png` | Selecting Ready parcels for one QR |
| `04-collection-qr.png` | Collection QR with transaction reference |
| `05-staff-dashboard.png` | Staff dashboard, register parcel, quick actions |
| `06-staff-scan-verify.png` | Staff scan and verification of student and parcels |
| `07-staff-collection-confirmed.png` | Collection confirmed, parcels marked Collected |
| `08-management-dashboard.png` | Management dashboard |
| `09-parcel-inventory.png` | Storage locations and parcel assignment |
| `10-staff-attendance.png` | Attendance records, overtime, monthly summary |
| `11-payroll.png` | Salary profiles and payroll draft |
| `12-reports-parcel.png` | Parcel and collection report preview |
| `13-announcements.png` | Announcements with audience and status |
| `14-user-accounts.png` | User account management |

## What changed for this evidence round

1. One-click launcher `run-prototype.cmd` (and `stop-prototype.cmd`), with
   automatic Maven and Tomcat setup, private MySQL instance, and database seeding.
2. Fixed: demo data was not loaded when the tables already existed, so login was
   impossible on a reused database.
3. Fixed: creating an account without email, name or role produced a server error
   instead of a validation message (FR-005). Validation is now explicit and
   null-safe.
4. Added `tests/` with 62 automated checks mapped to FR IDs and a screenshot script.
5. The launcher now starts Tomcat detached, so the server keeps running after the
   console window closes, and it always returns to port 8080.
