-- Read-only; authorized DBA with access to both isolated schemas.
WITH source_counts AS (
    SELECT 'ON_STATIONS' AS object_name, COUNT(*) AS row_count FROM HYDAT.ON_STATIONS
    UNION ALL SELECT 'DATA_SYMBOLS', COUNT(*) FROM HYDAT.DATA_SYMBOLS
    UNION ALL SELECT 'ON_DLY_FLOWS', COUNT(*) FROM HYDAT.ON_DLY_FLOWS
    UNION ALL SELECT 'V_DAILY_FLOW', COUNT(*) FROM HYDAT.V_DAILY_FLOW
), restored_counts AS (
    SELECT 'ON_STATIONS' AS object_name, COUNT(*) AS row_count FROM HYDAT_RESTORE_TEST.ON_STATIONS
    UNION ALL SELECT 'DATA_SYMBOLS', COUNT(*) FROM HYDAT_RESTORE_TEST.DATA_SYMBOLS
    UNION ALL SELECT 'ON_DLY_FLOWS', COUNT(*) FROM HYDAT_RESTORE_TEST.ON_DLY_FLOWS
    UNION ALL SELECT 'V_DAILY_FLOW', COUNT(*) FROM HYDAT_RESTORE_TEST.V_DAILY_FLOW
)
SELECT s.object_name, s.row_count AS source_count, r.row_count AS restored_count,
       CASE WHEN s.row_count = r.row_count THEN 'MATCH' ELSE 'MISMATCH' END AS result
FROM source_counts s JOIN restored_counts r ON r.object_name = s.object_name
ORDER BY s.object_name;
