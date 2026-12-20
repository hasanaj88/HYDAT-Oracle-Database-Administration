-- Run as the owner of the populated HYDAT lab schema.
-- Read-only validation; compare counts with the documented snapshot.
SELECT 'ON_STATIONS' AS object_name, COUNT(*) AS record_count FROM ON_STATIONS
UNION ALL SELECT 'DATA_SYMBOLS', COUNT(*) FROM DATA_SYMBOLS
UNION ALL SELECT 'ON_DLY_FLOWS', COUNT(*) FROM ON_DLY_FLOWS
UNION ALL SELECT 'V_DAILY_FLOW', COUNT(*) FROM V_DAILY_FLOW;

SELECT COUNT(*) AS orphan_station_rows FROM ON_DLY_FLOWS f
WHERE NOT EXISTS (
    SELECT 1 FROM ON_STATIONS s WHERE s.STATION_NUMBER = f.STATION_NUMBER
);
SELECT COUNT(*) AS null_station_refs FROM ON_DLY_FLOWS WHERE STATION_NUMBER IS NULL;

SELECT STATION_NUMBER, YEAR, MONTH, COUNT(*) AS duplicate_count
FROM ON_DLY_FLOWS GROUP BY STATION_NUMBER, YEAR, MONTH HAVING COUNT(*) > 1;

SELECT constraint_type, status, validated, COUNT(*) AS total
FROM user_constraints GROUP BY constraint_type, status, validated
ORDER BY constraint_type;

SELECT object_name, object_type, status FROM user_objects
WHERE status <> 'VALID' ORDER BY object_type, object_name;

SELECT object_name, status FROM user_objects WHERE object_name = 'V_DAILY_FLOW' AND object_type = 'VIEW';
SELECT name, referenced_name, referenced_type FROM user_dependencies
WHERE name = 'V_DAILY_FLOW' AND referenced_owner = USER;
