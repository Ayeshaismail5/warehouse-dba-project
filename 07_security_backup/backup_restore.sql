-- =====================================================================
-- 07_security_backup/backup_restore.sql             OWNER: Tooba
-- Data Pump DIRECTORY setup + Backup & Recovery Demo commands
-- =====================================================================

-- 1. Run as SYSTEM on XEPDB1:
CREATE OR REPLACE DIRECTORY wms_backup_dir AS 'C:\oracle_backups';
GRANT READ, WRITE ON DIRECTORY wms_backup_dir TO wms;

-- ---------------------------------------------------------------------
-- 2. Run in Windows CMD (ensure C:\oracle_backups folder exists first):
-- ---------------------------------------------------------------------

-- Export (Full WMS schema backup):
-- expdp system/NewPass123@localhost:1521/XEPDB1 schemas=WMS directory=wms_backup_dir dumpfile=wms_backup.dmp logfile=wms_exp.log

-- Recovery Demo Step A - Drop a table in SQL*Plus (connected as WMS):
-- DROP TABLE audit_log PURGE;

-- Recovery Demo Step B - Restore only that table from backup in CMD:
-- impdp system/NewPass123@localhost:1521/XEPDB1 tables=WMS.AUDIT_LOG directory=wms_backup_dir dumpfile=wms_backup.dmp logfile=wms_imp.log

-- Recovery Demo Step C - Verify in SQL*Plus (connected as WMS):
-- SELECT COUNT(*) FROM audit_log;

PROMPT Backup directory configured for WMS Data Pump operations.
