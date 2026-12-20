-- Read-only checks; run in the correct lab PDB as an authorized DBA.
-- Expected direct system privilege on HYDAT_REPORT: CREATE SESSION only.
SELECT grantee, privilege, admin_option FROM dba_sys_privs
WHERE grantee IN ('HYDAT_REPORT', 'HYDAT_RESTORE_TEST') ORDER BY grantee, privilege;

-- No directly granted roles after temporary recovery role cleanup.
SELECT grantee, granted_role, admin_option, default_role FROM dba_role_privs
WHERE grantee IN ('HYDAT_REPORT', 'HYDAT_RESTORE_TEST') ORDER BY grantee, granted_role;

-- Exactly three approved HYDAT SELECT grants for the reporting account.
SELECT owner, table_name, privilege, grantable FROM dba_tab_privs
WHERE grantee = 'HYDAT_REPORT' ORDER BY owner, table_name, privilege;

-- Unexpected direct object grants; should return zero rows.
SELECT owner, table_name, privilege, grantable FROM dba_tab_privs
WHERE grantee = 'HYDAT_REPORT'
  AND NOT (owner = 'HYDAT' AND privilege = 'SELECT' AND grantable = 'NO'
           AND table_name IN ('ON_STATIONS','DATA_SYMBOLS','V_DAILY_FLOW'));

-- Missing approved direct SELECT grants; should return zero rows.
WITH approved AS (
    SELECT 'ON_STATIONS' AS table_name FROM dual
    UNION ALL SELECT 'DATA_SYMBOLS' FROM dual
    UNION ALL SELECT 'V_DAILY_FLOW' FROM dual
)
SELECT table_name FROM approved a
WHERE NOT EXISTS (
    SELECT 1 FROM dba_tab_privs p
    WHERE p.grantee = 'HYDAT_REPORT' AND p.owner = 'HYDAT'
      AND p.privilege = 'SELECT' AND p.grantable = 'NO'
      AND p.table_name = a.table_name
);

-- Verify that no temporary directory rights remain on the recovery account.
SELECT owner, table_name, privilege FROM dba_tab_privs
WHERE grantee = 'HYDAT_RESTORE_TEST' AND table_name = 'DATA_PUMP_DIR'
  AND privilege IN ('READ','WRITE');

-- Direct grants alone are not exhaustive: examine column grants and PUBLIC
-- and recursively inherited role/system/object privileges before sign-off.
SELECT owner, table_name, column_name, privilege FROM dba_col_privs
WHERE grantee = 'HYDAT_REPORT';
