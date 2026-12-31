"""Acceptance-criteria checks for the UniParcel prototype (SRS FR-001 to FR-026).

Each check reads like one line of the SRS acceptance criterion, so the output can
be pasted into the FYP progress evidence.

Run after starting the prototype with run-prototype.cmd:
    python tests\test_acceptance.py
"""
import sys

from common import BASE, check, has, login, sql, summary

student, _ = login("student1", "student123")
staff, _ = login("staff1", "staff123")
manager, _ = login("manager1", "manager123")

# FR-002 role separation in both directions
check("FR-002", "staff blocked from the management dashboard",
      staff.get(f"{BASE}/management/dashboard", allow_redirects=False, timeout=20).status_code in (302, 403))
check("FR-002", "management blocked from the student dashboard",
      manager.get(f"{BASE}/student/dashboard", allow_redirects=False, timeout=20).status_code in (302, 403))

# FR-003 change password rules
r = student.post(f"{BASE}/account/password",
                 data={"currentPassword": "wrong", "newPassword": "student1234", "confirmPassword": "student1234"},
                 allow_redirects=True, timeout=20)
check("FR-003", "wrong current password is rejected", has(r.text, "current password"))

r = student.post(f"{BASE}/account/password",
                 data={"currentPassword": "student123", "newPassword": "abc", "confirmPassword": "abc"},
                 allow_redirects=True, timeout=20)
check("FR-003", "short new password is rejected", has(r.text, "at least") or has(r.text, "too short"))

# FR-005 account management
r = manager.post(f"{BASE}/management/users",
                 data={"action": "create", "username": "student1", "password": "secret123",
                       "name": "Duplicate User", "email": "dup@unisza.edu.my", "role": "STUDENT",
                       "status": "ACTIVE", "programme": "BSc IT"}, allow_redirects=True, timeout=20)
check("FR-005", "duplicate username is rejected", has(r.text, "already in use"))

r = manager.post(f"{BASE}/management/users",
                 data={"action": "create", "username": "test_student_x", "password": "secret123",
                       "name": "Test Student", "email": "test.x@unisza.edu.my", "role": "STUDENT",
                       "status": "ACTIVE", "programme": "BSc IT"}, allow_redirects=True, timeout=20)
created = sql("SELECT UserID FROM user WHERE Username='test_student_x';")
check("FR-005", "management can create an account", created.isdigit())

r = manager.post(f"{BASE}/management/users",
                 data={"action": "create", "username": "test_staff_y", "password": "secret123",
                       "name": "Test Staff", "email": "test.y@unisza.edu.my", "role": "STAFF"},
                 allow_redirects=True, timeout=20)
check("FR-005", "staff account without a position is rejected", has(r.text, "position is required"))

if created.isdigit():
    user_id = created.splitlines()[0]
    manager.post(f"{BASE}/management/users",
                 data={"action": "status", "userId": user_id, "status": "DISABLED"},
                 allow_redirects=True, timeout=20)
    disabled, _ = login("test_student_x", "secret123")
    r = disabled.get(f"{BASE}/student/dashboard", allow_redirects=False, timeout=20)
    check("FR-005", "disabled account cannot sign in", r.status_code in (302, 403), r.status_code)
    sql("DELETE FROM student WHERE UserID=(SELECT UserID FROM user WHERE Username='test_student_x');")
    sql("DELETE FROM user WHERE Username='test_student_x';")

# FR-006 parcel registration rules
staff.post(f"{BASE}/staff/parcels/new",
           data={"trackingNo": "TRK-DUP-001", "courier": "J&T", "studentId": "1",
                 "arrivalDate": "2026-12-20"}, allow_redirects=True, timeout=20)
r = staff.post(f"{BASE}/staff/parcels/new",
               data={"trackingNo": "TRK-DUP-001", "courier": "J&T", "studentId": "1",
                     "arrivalDate": "2026-12-20"}, allow_redirects=True, timeout=20)
check("FR-006", "duplicate tracking number is rejected", has(r.text, "already registered"))

r = staff.post(f"{BASE}/staff/parcels/new",
               data={"trackingNo": "", "courier": "", "studentId": "", "arrivalDate": ""},
               allow_redirects=True, timeout=20)
check("FR-006", "missing parcel details are rejected",
      has(r.text, "required") or has(r.text, "select a student"))

# FR-008 invalid status change
collected = sql("SELECT ParcelID FROM parcel WHERE ParcelStatus='COLLECTED' LIMIT 1;")
if collected.isdigit():
    parcel_id = collected.splitlines()[0]
    r = staff.post(f"{BASE}/staff/parcels/status", data={"action": "ready", "parcelId": parcel_id},
                   allow_redirects=True, timeout=20)
    check("FR-008", "collected parcel cannot go back to Ready",
          has(r.text, "cannot be changed") or has(r.text, "only an arrived"))
    status = sql(f"SELECT ParcelStatus FROM parcel WHERE ParcelID={parcel_id};")
    check("FR-008", "invalid status change is not saved", status == "COLLECTED", status)

# FR-012 storage location rules
r = manager.post(f"{BASE}/management/inventory",
                 data={"action": "saveLocation", "locationCode": "LOC-A1", "zone": "Zone A",
                       "shelf": "S1", "capacity": "10"}, allow_redirects=True, timeout=20)
check("FR-012", "duplicate location code is rejected", has(r.text, "already exists"))

r = manager.post(f"{BASE}/management/inventory",
                 data={"action": "saveLocation", "locationCode": "TEST-0", "zone": "Zone T",
                       "shelf": "S9", "capacity": "0"}, allow_redirects=True, timeout=20)
check("FR-012", "zero capacity is rejected", has(r.text, "capacity"))
check("FR-012", "invalid capacity is not saved",
      sql("SELECT COUNT(*) FROM storage_location WHERE LocationCode='TEST-0';") == "0")

# FR-013 capacity is enforced
manager.post(f"{BASE}/management/inventory",
             data={"action": "saveLocation", "locationCode": "TEST-FULL", "zone": "Zone T",
                   "shelf": "S7", "capacity": "1"}, allow_redirects=True, timeout=20)
tiny = sql("SELECT LocationID FROM storage_location WHERE LocationCode='TEST-FULL';").splitlines()
free = sql("SELECT ParcelID FROM parcel WHERE LocationID IS NULL AND ParcelStatus<>'COLLECTED' LIMIT 2;").splitlines()
if tiny and len(free) >= 2:
    location_id = tiny[0]
    manager.post(f"{BASE}/management/inventory",
                 data={"action": "assignParcel", "parcelId": free[0], "locationId": location_id},
                 allow_redirects=True, timeout=20)
    r = manager.post(f"{BASE}/management/inventory",
                     data={"action": "assignParcel", "parcelId": free[1], "locationId": location_id},
                     allow_redirects=True, timeout=20)
    check("FR-013", "assignment to a full location is rejected", has(r.text, "is full"))
    moved = sql(f"SELECT LocationID FROM parcel WHERE ParcelID={free[1]};")
    check("FR-013", "second parcel is not moved into the full location", moved in ("", "NULL"), moved)
else:
    print("SKIP [FR-013] the demo data has no two unassigned parcels to test capacity")

# FR-014 location lookup
r = staff.get(f"{BASE}/staff/lookup", params={"tracking": "NO-SUCH-TRACKING"}, timeout=20)
check("FR-014", "unknown tracking number shows not-found", has(r.text, "not found"))

known = sql("SELECT TrackingNumber FROM parcel WHERE LocationID IS NOT NULL LIMIT 1;")
if known:
    r = staff.get(f"{BASE}/staff/lookup", params={"tracking": known}, timeout=20)
    check("FR-014", "known tracking number shows the location", not has(r.text, "not found"))

# FR-015 attendance validation
r = manager.post(f"{BASE}/management/attendance",
                 data={"action": "create", "staffId": "1", "workDate": "2026-12-29",
                       "clockIn": "18:00", "clockOut": "08:00", "status": "PRESENT"},
                 allow_redirects=True, timeout=20)
check("FR-015", "clock-out before clock-in is rejected", has(r.text, "later than clock-in"))
check("FR-015", "invalid attendance is not saved",
      sql("SELECT COUNT(*) FROM attendance_record WHERE WorkDate='2026-12-29' AND ClockIn='18:00:00';") == "0")

# FR-017 overtime calculation
manager.post(f"{BASE}/management/attendance",
             data={"action": "create", "staffId": "1", "workDate": "2026-12-30",
                   "clockIn": "08:00", "clockOut": "19:00", "status": "PRESENT"},
             allow_redirects=True, timeout=20)
overtime = sql("SELECT OvertimeHours FROM attendance_record WHERE WorkDate='2026-12-30';")
check("FR-017", "11 hour day gives 3.00 overtime hours",
      bool(overtime) and abs(float(overtime) - 3.0) < 0.01, overtime)

# FR-019 salary validation
r = manager.post(f"{BASE}/management/payroll/salary",
                 data={"action": "save", "staffId": "1", "baseSalary": "-100", "overtimeRate": "10",
                       "allowance": "50", "effectiveDate": "2026-12-01"}, allow_redirects=True, timeout=20)
check("FR-019", "negative salary is rejected",
      has(r.text, "negative") or has(r.text, "zero or greater"))

# FR-020 payroll draft
r = manager.post(f"{BASE}/management/payroll",
                 data={"action": "generate", "monthValue": "12", "yearValue": "2026"},
                 allow_redirects=True, timeout=40)
check("FR-020", "payroll draft generation reports a result",
      has(r.text, "draft") or has(r.text, "generated") or has(r.text, "missing"), r.text[:300])

# FR-021 finalise locks the monthly payroll
r = manager.post(f"{BASE}/management/payroll",
                 data={"action": "finalise", "monthValue": "12", "yearValue": "2026"},
                 allow_redirects=True, timeout=40)
check("FR-021", "payroll can be finalised",
      has(r.text, "finalised and locked") or has(r.text, "already finalised"))
r = manager.post(f"{BASE}/management/payroll",
                 data={"action": "generate", "monthValue": "12", "yearValue": "2026"},
                 allow_redirects=True, timeout=40)
check("FR-021", "finalised payroll cannot be regenerated", has(r.text, "already finalised"))

# FR-022 announcement validation
r = manager.post(f"{BASE}/management/announcements",
                 data={"action": "save", "title": "", "content": "", "audience": "ALL",
                       "status": "PUBLISHED"}, allow_redirects=True, timeout=20)
check("FR-022", "empty announcement is rejected", has(r.text, "title is required"))

# FR-023 drafts stay hidden from users
manager.post(f"{BASE}/management/announcements",
             data={"action": "save", "title": "DRAFT-MARKER-9231", "content": "draft body",
                   "audience": "ALL", "status": "DRAFT"}, allow_redirects=True, timeout=20)
check("FR-023", "draft is stored with status DRAFT",
      int(sql("SELECT COUNT(*) FROM announcement WHERE Title='DRAFT-MARKER-9231' AND Status='DRAFT';") or 0) >= 1)
check("FR-023", "draft is hidden from the student dashboard",
      not has(student.get(f"{BASE}/student/dashboard", timeout=20).text, "DRAFT-MARKER-9231"))

# FR-024 to FR-026 report date range validation
for fr, kind in (("FR-024", "parcel"), ("FR-025", "attendance"), ("FR-026", "payroll")):
    r = manager.get(f"{BASE}/management/reports",
                    params={"type": kind, "from": "2026-12-31", "to": "2026-12-01"}, timeout=40)
    check(fr, f"{kind} report rejects from after to", has(r.text, "range") or has(r.text, "after"))

sys.exit(summary())
