"""Shared helpers for the UniParcel prototype tests.

Environment overrides:
  UNIPARCEL_BASE      base URL, default http://localhost:8080/uniparcel
  UNIPARCEL_DB_PORT   prototype MySQL port, default 3307
  UNIPARCEL_MYSQL     full path to mysql.exe (auto-detected when omitted)
"""
import glob
import os
import subprocess

import requests

BASE = os.environ.get("UNIPARCEL_BASE", "http://localhost:8080/uniparcel").rstrip("/")
DB_PORT = os.environ.get("UNIPARCEL_DB_PORT", "3307")
DB_NAME = "UniParcelDB"

results = []


def _find_mysql():
    override = os.environ.get("UNIPARCEL_MYSQL")
    if override and os.path.exists(override):
        return override
    patterns = [
        r"C:\Program Files\MySQL\*\bin\mysql.exe",
        r"C:\Program Files\MariaDB *\bin\mysql.exe",
        r"C:\xampp\mysql\bin\mysql.exe",
    ]
    for pattern in patterns:
        hits = sorted(glob.glob(pattern), reverse=True)
        if hits:
            return hits[0]
    raise SystemExit("mysql.exe not found. Set UNIPARCEL_MYSQL to its full path.")


MYSQL = _find_mysql()


def sql(query):
    """Run a query against the prototype database and return stdout as text."""
    p = subprocess.run(
        [MYSQL, "--protocol=TCP", "-h", "127.0.0.1", "-P", DB_PORT, "-uuniparcel",
         "--default-character-set=utf8mb4", "-N", "-B", "-D", DB_NAME, "-e", query],
        capture_output=True, text=True,
        env={"MYSQL_PWD": "uniparcel", "SystemRoot": os.environ.get("SystemRoot", r"C:\Windows")},
    )
    return p.stdout.strip()


def check(fr, name, ok, detail=""):
    results.append((fr, name, bool(ok), detail))
    print(("PASS " if ok else "FAIL ") + f"[{fr}] {name}" + ("" if ok else f"  -> {detail}"))
    return bool(ok)


def has(text, needle):
    return needle.lower() in text.lower()


def login(user, password):
    session = requests.Session()
    response = session.post(f"{BASE}/login", data={"username": user, "password": password},
                            allow_redirects=False, timeout=20)
    return session, response


def summary():
    fails = [x for x in results if not x[2]]
    print(f"\n{len(results) - len(fails)}/{len(results)} checks passed")
    if fails:
        print("FAILURES:")
        for fr, name, _, _ in fails:
            print(f"  [{fr}] {name}")
    return 0 if not fails else 1
