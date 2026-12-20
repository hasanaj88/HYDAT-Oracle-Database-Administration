-- Run ONLY as HYDAT_REPORT on an authorized disposable lab schema.
-- Login itself is a separate check. All DML predicates match zero rows.
-- Do not use SET TRANSACTION READ ONLY: it could hide excessive privileges.
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'HYDAT_REPORT' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Connect as HYDAT_REPORT before running these tests.');
    END IF;
END;
/

SELECT COUNT(*) AS station_count FROM HYDAT.ON_STATIONS;
SELECT COUNT(*) AS symbol_count FROM HYDAT.DATA_SYMBOLS;
SELECT COUNT(*) AS view_count FROM HYDAT.V_DAILY_FLOW;

DECLARE
    PROCEDURE expect_denied(p_label VARCHAR2, p_sql VARCHAR2) IS
    BEGIN
        BEGIN
            EXECUTE IMMEDIATE p_sql;
        EXCEPTION
            WHEN OTHERS THEN
                -- ORA-01031 or ORA-41900 (missing privilege on the project's version).
                IF SQLCODE IN (-1031, -41900) THEN
                    DBMS_OUTPUT.PUT_LINE('PASS: ' || p_label || ' denied (' || SQLCODE || ')');
                    RETURN;
                END IF;
                RAISE;
        END;
        RAISE_APPLICATION_ERROR(-20002, 'FAIL: ' || p_label || ' unexpectedly permitted');
    END;
BEGIN
    expect_denied('INSERT', 'INSERT INTO HYDAT.ON_STATIONS (STATION_NUMBER) SELECT STATION_NUMBER FROM HYDAT.ON_STATIONS WHERE 1=0');
    expect_denied('UPDATE', 'UPDATE HYDAT.ON_STATIONS SET STATION_NAME = STATION_NAME WHERE 1=0');
    expect_denied('DELETE', 'DELETE FROM HYDAT.ON_STATIONS WHERE 1=0');
    ROLLBACK;
END;
/
ROLLBACK;
