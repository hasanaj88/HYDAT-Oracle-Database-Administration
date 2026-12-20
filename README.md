# HYDAT — Oracle Database Administration

A collaborative CST8276 database project at Algonquin College using selected historical hydrometric data from Environment and Climate Change Canada (ECCC), Oracle and Microsoft Power BI.

**Individual contributor:** Hasan Alzangana

**Scope:** Oracle implementation support, troubleshooting, security and access-control testing, logical schema backup and isolated recovery verification. Original schema design, normalization and Power BI report development were owned by other team members.

## Individual contributions

- Prepared the supplied Oracle schema and imported selected Ontario CSV data using SQL*Loader, including resolving missing trailing fields and cleaning residual records from an earlier failed import.
- Preserved textual station identifiers and verified referential integrity.
- Configured a separate read-only reporting account with direct SELECT access to only three approved reporting objects.
- Executed seven positive and negative access-control checks; login and three approved reads succeeded, and INSERT, UPDATE and DELETE were denied.
- Exported the HYDAT schema with Oracle Data Pump and restored it to a different test schema without overwriting the original.
- Compared four source and restored object counts, checked constraint enforcement, view validity and orphan references.
- Identified and revoked three unnecessary reporting-account SELECT grants on restored objects and removed temporary recovery-account privileges.

## Documented results (20–21 November 2026)

| Object | Source | Isolated restore |
| --- | ---: | ---: |
| ON_STATIONS | 1,119 | 1,119 |
| DATA_SYMBOLS | 5 | 5 |
| ON_DLY_FLOWS | 81,919 | 81,919 |
| V_DAILY_FLOW (view) | 2,483,768 | 2,483,768 |

| Check | Historical observed result |
| --- | --- |
| Positive and negative access-control tests | 7/7 passed |
| Invalid objects | 0 |
| Enabled and validated constraints | 9 (5 CHECK, 3 PRIMARY KEY, 1 FOREIGN KEY) |
| Orphan station references | 0 |
| NULL station references | 0 |
| Restored count checks | 4/4 matched |
| Direct reporting object grants after cleanup | 3 approved SELECT grants |
| Restore-account temporary import role and directory grants | Removed and verified absent |

These numbers are from the individual's consolidated project report, not from a new Oracle execution of this repository. The view count represents rows returned by the view, not a stored table.

## Data flow

```text
ECCC HYDAT historical data (Ontario subset)
         |
CSV preparation / SQL*Loader
         |
Oracle HYDAT schema
  ON_STATIONS  -->  ON_DLY_FLOWS (station FK)
  DATA_SYMBOLS      V_DAILY_FLOW (view)
         |
Least-privilege reporting account
         |
Power BI reporting (team contribution)

Separate logical backup path:
HYDAT -- expdp --> private dump -- impdp --> isolated restore schema
                                      |--> validation / privilege cleanup
```

## Repository contents

- `sql/validation/01_integrity.sql`: schema owner validation queries.
- `sql/security/01_audit_direct_grants.sql`: DBA-level direct grant checks.
- `sql/security/02_reporting_access_test.sql`: reporting login, allowed reads and zero-row DML denial checks.
- `sql/validation/02_compare_restore.sql`: source versus restored count comparison.
- `backup-recovery/`: sanitized Data Pump parameter templates and recovery checklist.
- `tools/verify_source_csv.py`: offline verification of the supplied CSV files (files not included).
- `docs/evidence.md`: historical evidence and current verification scope.

SQL files are reconstructed portfolio examples based on the individual report and the supplied schema. They are not the team's original setup scripts or a claim that these exact files ran during the course.

## How to reproduce

Use an authorized **isolated Oracle lab**, with the three source tables and the daily flow view already populated. Connect to the correct project PDB, not the CDB root. No real account passwords, data, dump files, report screenshots or shared team code are included.

1. As the schema owner, run `sql/validation/01_integrity.sql` and review the counts and integrity results.
2. As an authorized DBA, provision a separate reporting login with CREATE SESSION only and grant SELECT on the three approved objects. Review `sql/security/01_audit_direct_grants.sql` to check direct privileges; review inherited and PUBLIC privileges separately.
3. Connect as the reporting user to a disposable copy of the schema, with normal read/write transaction mode, and run `sql/security/02_reporting_access_test.sql`. The three DML tests target zero rows by design. Never run privilege tests against a production schema.
4. Follow the separate [logical backup and restore checklist](backup-recovery/README.md). After an isolated restore, an authorized DBA can compare counts using `sql/validation/02_compare_restore.sql`.

For offline verification, if you separately have permission to retain the three CSV files, run:

```bash
python tools/verify_source_csv.py "path/to/csv-folder"
```

## Tools and methods

Oracle AI Database 26ai Free · SQL*Plus · SQL*Loader · Oracle Data Pump · Oracle SQL · relational integrity · least privilege · Power BI integration (team scope).

## Data attribution and limits

Data source: Environment and Climate Change Canada, [Historical Hydrometric Data (HYDAT)](https://open.canada.ca/data/en/dataset/1ee9e14d-0814-5201-a3be-705809d8ee0e). See the dataset's licence terms and [Open Government Licence – Canada](https://open.canada.ca/en/open-government-licence-canada). This project is an academic portfolio, not a government service or endorsement.

This demonstrates **logical schema recovery**, not RMAN physical backups, point-in-time recovery, row-by-row equivalence, or a complete database security audit. This repository intentionally excludes group-provided source files, the dataset, private database backups, and credentials.
