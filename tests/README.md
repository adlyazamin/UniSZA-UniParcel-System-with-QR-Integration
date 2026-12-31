# Prototype tests and evidence

Run the prototype first:

```powershell
run-prototype.cmd
```

Then, in a second terminal from the project folder:

```powershell
python -m pip install requests
python tests\test_e2e.py          # happy path through every module
python tests\test_acceptance.py   # SRS acceptance criteria, incl. rejected cases
python -m pip install playwright
python tests\capture_screens.py   # saves docs\evidence\*.png
```

`test_acceptance.py` changes demo data on purpose (it registers a parcel, records
attendance, finalises a payroll and saves a draft announcement) so it can prove
the rejected cases. Run `run-prototype.cmd -Reset` to put the demo data back.

## Files

| File | Purpose |
| --- | --- |
| `common.py` | Shared login, SQL and result helpers. Reads `UNIPARCEL_BASE`, `UNIPARCEL_DB_PORT`, `UNIPARCEL_MYSQL`. |
| `test_e2e.py` | FR-001, FR-002, FR-004, FR-007, FR-009, FR-010, FR-011, FR-024 happy path. |
| `test_acceptance.py` | Rejected cases and stored values for FR-001 to FR-026. |
| `capture_screens.py` | Screenshots of all 14 screens into `docs\evidence`. |

Test environment used: Windows 11, JDK 24, Tomcat 11.0.30, MySQL 8.0.43 on port
3307, Python 3.14. Result on 31 December 2026: `test_e2e.py` 31/31 checks passed,
`test_acceptance.py` 31/31 checks passed.
