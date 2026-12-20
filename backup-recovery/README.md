# Logical backup and recovery (isolated lab only)

Historical result: successful HYDAT logical schema export on 20 November 2026, followed by a remapped recovery to HYDAT_RESTORE_TEST. Four source/restored counts matched. The source schema was not overwritten.

The templates here contain no passwords and are illustrative replacements, not actual historical parameter files.

1. Verify the correct PDB and a new, approved empty restore schema. The DBA must provision suitable schema quotas and temporarily authorize only the Data Pump access necessary for the chosen operation. Use a protected server-side directory object. Keep all dumps and logs outside the repository.
2. Copy the export template to a local parameter file and use a new unique dump/log name. Check permissions and capacity before executing. The source schema owner or authorized export operator runs, with password entered at the interactive prompt:

   ```text
   expdp HYDAT@FREEPDB1 PARFILE=export.par.local
   ```

3. Inspect the export log for successful completion and errors. Retain the dump privately, with controlled access.
4. Copy the import template to a local parameter file, using the exact exported dump filename. An appropriately authorized recovery operator first reviews the generated DDL using an import review parameter file containing SQLFILE (no execution of generated DDL). Review all remapped objects, grants and tablespaces.
5. Verify the target is different from the original schema and empty. Execute import only in the isolated lab, using an authorized recovery operator (replace RECOVERY_OPERATOR with your authorized account):

   ```text
   impdp RECOVERY_OPERATOR@FREEPDB1 PARFILE=import.par.local
   ```

   TABLE_EXISTS_ACTION=SKIP is a fallback, not protection against all metadata changes: do not import into an existing working schema. Do not use REPLACE or TRUNCATE.
6. Review the import log and compare all four counts using the provided comparison query; verify constraints, view dependencies, invalid objects, and orphan station references in the restored schema.
7. Review and revoke any temporary Data Pump role and directory privileges that were directly granted for recovery. Review accidental grants to the reporting account on the restored schema. Use the audit SQL and verify expected results. Revoke only grants that actually exist and have been confirmed unnecessary by the DBA.
8. Retain audit evidence privately. A matching count is not proof of identical row contents. Data Pump is logical schema export/import, not RMAN physical recovery.

References: [Oracle Data Pump Export parameters](https://docs.oracle.com/en/database/oracle/oracle-database/26/sutil/parameters-available-command-line-mode-export-oracle-data-pump.html), [Oracle Data Pump Import](https://docs.oracle.com/en/database/oracle/oracle-database/21/sutil/oracle-datapump-import-utility.html).
