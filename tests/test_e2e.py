"""End-to-end happy-path checks for the UniParcel prototype (FR-001 to FR-026).

Run after starting the prototype with run-prototype.cmd:
    python tests\test_e2e.py
"""
import re
import sys

from common import BASE, check, has, login, summary

# FR-001 login
stu, resp = login("student1", "student123")
check("FR-001", "student1 sign-in redirects to the dashboard",
      resp.status_code == 302 and "/student/dashboard" in resp.headers.get("Location", ""),
      f"{resp.status_code} {resp.headers.get('Location')}")

dashboard = stu.get(f"{BASE}/student/dashboard", timeout=20)
check("FR-007", "student dashboard lists parcels", dashboard.status_code == 200 and has(dashboard.text, "tracking"))

_, bad = login("student1", "wrongpass")
check("FR-001", "wrong password is rejected",
      bad.status_code == 200 and has(bad.text, "incorrect username or password"))

_, second = login("student2", "student123")
check("FR-001", "second student account signs in", second.status_code == 302)

# FR-002 role separation
r = stu.get(f"{BASE}/management/dashboard", allow_redirects=False, timeout=20)
check("FR-002", "student blocked from the management dashboard", r.status_code in (302, 403), r.status_code)
r = stu.get(f"{BASE}/management/inventory", allow_redirects=False, timeout=20)
check("FR-002", "student blocked from parcel inventory", r.status_code in (302, 403), r.status_code)

# FR-009 select parcels, generate one collection QR
select_page = stu.get(f"{BASE}/student/select", timeout=20)
parcel_ids = re.findall(r'name="parcelIds"[^>]*value="(\d+)"', select_page.text)
check("FR-009", "ready parcels are offered for selection", len(parcel_ids) > 0, parcel_ids)
if not parcel_ids:
    sys.exit(summary())

r = stu.post(f"{BASE}/student/select", data={"parcelIds": parcel_ids[:2]}, allow_redirects=False, timeout=20)
check("FR-009", "generating a QR redirects to the QR page",
      r.status_code == 302 and "/student/qr" in r.headers.get("Location", ""),
      f"{r.status_code} {r.headers.get('Location')}")

qr_page = stu.get(f"{BASE}/student/qr", timeout=20)
code_match = re.search(r"(COL-\d{8}-\d+)", qr_page.text)
check("FR-009", "QR page shows the collection code", bool(code_match))
code = code_match.group(1) if code_match else "COL-00000000-0000"

image = stu.get(f"{BASE}/qr-image", params={"token": code}, timeout=20)
check("FR-009", "QR image is served as PNG",
      image.status_code == 200 and image.headers.get("Content-Type", "").startswith("image/"),
      image.status_code)

r = stu.post(f"{BASE}/student/select", data={}, allow_redirects=True, timeout=20)
check("FR-009", "empty selection is rejected", has(r.text, "select at least one") or has(r.text, "no parcel"))

# FR-010 / FR-011 staff scan and confirm
staff, resp = login("staff1", "staff123")
check("FR-001", "staff1 signs in", resp.status_code == 302)

scan = staff.get(f"{BASE}/staff/scan", params={"code": code}, timeout=20)
check("FR-010", "valid QR code shows the student and parcels", scan.status_code == 200 and has(scan.text, "student"))
check("FR-010", "scan page exposes the transaction id", 'name="transactionId"' in scan.text)

invalid = staff.get(f"{BASE}/staff/scan", params={"code": "COL-20200101-9999"}, timeout=20)
check("FR-010", "invalid code shows a scan error", invalid.status_code == 200 and has(invalid.text, "not"))

tx = re.search(r'name="transactionId"[^>]*value="(\d+)"', scan.text)
tx_id = tx.group(1) if tx else "0"

r = staff.post(f"{BASE}/staff/scan", data={"transactionId": tx_id}, allow_redirects=True, timeout=20)
check("FR-010", "confirmation is blocked without the identity checkbox", has(r.text, "tick the confirmation"))

r = staff.post(f"{BASE}/staff/scan", data={"transactionId": tx_id, "confirmCheck": "yes"},
               allow_redirects=True, timeout=20)
check("FR-011", "confirmed collection succeeds", has(r.text, "collection confirmed"))

again = staff.get(f"{BASE}/staff/scan", params={"code": code}, timeout=20)
check("FR-011", "a used code cannot be reused",
      has(again.text, "used") or has(again.text, "expired") or has(again.text, "no longer"))

# Management module pages
mgr, resp = login("manager1", "manager123")
check("FR-001", "manager1 signs in", resp.status_code == 302)

pages = [
    ("FR-018", "/management/attendance"),
    ("FR-019", "/management/payroll/salary"),
    ("FR-020", "/management/payroll"),
    ("FR-024", "/management/reports"),
    ("FR-012", "/management/inventory"),
    ("FR-022", "/management/announcements"),
    ("FR-005", "/management/users"),
    ("FR-023", "/notices"),
]
for fr, path in pages:
    r = mgr.get(f"{BASE}{path}", timeout=30)
    check(fr, f"{path} loads", r.status_code == 200, r.status_code)

r = mgr.get(f"{BASE}/management/reports", params={"type": "parcel", "from": "2026-12-01", "to": "2026-12-31"}, timeout=60)
check("FR-024", "parcel report preview renders", r.status_code == 200)

r = mgr.get(f"{BASE}/management/reports/export",
            params={"type": "parcel", "from": "2026-12-01", "to": "2026-12-31"}, timeout=120)
check("FR-024", "parcel report exports a PDF",
      r.status_code == 200 and r.content[:4] == b"%PDF", r.headers.get("Content-Type"))

# FR-004 logout
r = stu.get(f"{BASE}/logout", allow_redirects=False, timeout=20)
check("FR-004", "logout returns to the login page", r.status_code == 302 and "/login" in r.headers.get("Location", ""))
r = stu.get(f"{BASE}/student/dashboard", allow_redirects=False, timeout=20)
check("FR-004", "session is closed after logout", r.status_code in (302, 403))

sys.exit(summary())
