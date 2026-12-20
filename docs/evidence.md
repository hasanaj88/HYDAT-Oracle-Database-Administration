# Evidence and scope

## Historical evidence (individual work report, 20–21 November 2026)

- Seven reporting-account tests: login, three approved SELECTs, denied INSERT, UPDATE and DELETE (recorded ORA-41900).
- Logical schema export completed 20 November at 15:40:17; remapped import completed at 15:58:53.
- Source/restored counts: stations 1,119; symbols 5; monthly flows 81,919; derived daily view 2,483,768.
- 9 enabled and validated constraints; zero invalid objects, orphan records, or null station references.
- Three unnecessary restore-schema SELECT grants on the reporting account revoked and verified absent.
- Temporary recovery role and direct READ/WRITE directory privileges removed and verified absent.
- Part of the work was implementation support using group-supplied schema/data. It was not the original schema design or creation of the Power BI report.

## Offline portfolio verification

The separately supplied CSV package was inspected without importing it into Oracle. An offline verifier counted 1,119 distinct stations, 5 distinct symbols, 81,919 monthly records, and 2,483,768 nonempty flow measurements on valid calendar days. It found zero duplicate monthly composite keys, zero orphan station rows, zero nonempty invalid-calendar-day flow values, and zero unrecognized nonempty symbols on valid flow rows. Source years were 2010–2026 (the project report used 2010–2024 for complete-year analytics).

This verifies the provided source file contents and reproduces the view row-count logic for those files; it is not a new database execution. Recreated SQL scripts and Data Pump templates still require testing in an authorized isolated Oracle environment. The archived source and individual report are not redistributed.
