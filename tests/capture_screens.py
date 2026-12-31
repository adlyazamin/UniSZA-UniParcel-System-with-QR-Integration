"""Save screenshots of every prototype screen into docs/evidence.

Uses the Microsoft Edge or Google Chrome already installed on the machine through
Playwright, so no browser download is needed:

    python -m pip install playwright
    python tests\capture_screens.py

Start the prototype first with run-prototype.cmd. The database is not reset, so the
collection code in the screenshots comes from the parcels that are Ready now.
"""
import os
import re
import sys

from playwright.sync_api import sync_playwright

from common import BASE

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "docs", "evidence")


def shot(page, path, name):
    page.goto(BASE + path, wait_until="networkidle")
    page.wait_for_timeout(400)
    page.screenshot(path=os.path.join(OUT, name + ".png"), full_page=True)
    print("saved", name + ".png")


def main():
    os.makedirs(OUT, exist_ok=True)
    with sync_playwright() as p:
        for channel in ("msedge", "chrome"):
            try:
                browser = p.chromium.launch(channel=channel, headless=True)
                break
            except Exception:
                browser = None
        if browser is None:
            sys.exit("Edge or Chrome not found. Install one, or run 'playwright install chromium'.")

        page = browser.new_context(viewport={"width": 1440, "height": 900}).new_page()
        shot(page, "/login", "01-login")

        page.fill('input[name="username"]', "student1")
        page.fill('input[name="password"]', "student123")
        page.click('button[type="submit"]')
        page.wait_for_load_state("networkidle")
        shot(page, "/student/dashboard", "02-student-dashboard")

        page.goto(BASE + "/student/select", wait_until="networkidle")
        for box in page.query_selector_all('input[name="parcelIds"]')[:2]:
            box.check()
        page.screenshot(path=os.path.join(OUT, "03-student-select-parcels.png"), full_page=True)
        print("saved 03-student-select-parcels.png")
        page.click('button[type="submit"]')
        page.wait_for_load_state("networkidle")
        page.screenshot(path=os.path.join(OUT, "04-collection-qr.png"), full_page=True)
        print("saved 04-collection-qr.png")
        match = re.search(r"COL-\d{8}-\d+", page.inner_text("body"))
        collection_code = match.group(0) if match else ""
        page.goto(BASE + "/logout", wait_until="networkidle")

        page.fill('input[name="username"]', "staff1")
        page.fill('input[name="password"]', "staff123")
        page.click('button[type="submit"]')
        page.wait_for_load_state("networkidle")
        shot(page, "/staff/dashboard", "05-staff-dashboard")

        if collection_code:
            page.goto(f"{BASE}/staff/scan?code={collection_code}", wait_until="networkidle")
            page.screenshot(path=os.path.join(OUT, "06-staff-scan-verify.png"), full_page=True)
            print("saved 06-staff-scan-verify.png")
            box = page.query_selector('input[name="confirmCheck"]')
            if box:
                box.check()
                page.click('button[type="submit"]')
                page.wait_for_load_state("networkidle")
            shot(page, "/staff/dashboard", "07-staff-collection-confirmed")
        page.goto(BASE + "/logout", wait_until="networkidle")

        page.fill('input[name="username"]', "manager1")
        page.fill('input[name="password"]', "manager123")
        page.click('button[type="submit"]')
        page.wait_for_load_state("networkidle")
        shot(page, "/management/dashboard", "08-management-dashboard")
        shot(page, "/management/inventory", "09-parcel-inventory")
        shot(page, "/management/attendance", "10-staff-attendance")
        shot(page, "/management/payroll", "11-payroll")
        shot(page, "/management/reports?type=parcel&from=2026-12-01&to=2026-12-31", "12-reports-parcel")
        shot(page, "/management/announcements", "13-announcements")
        shot(page, "/management/users", "14-user-accounts")

        browser.close()
    print("done")


if __name__ == "__main__":
    main()
