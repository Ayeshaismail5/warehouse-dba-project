-- =====================================================================
-- tests/run_all.sql    One command to rebuild and test everything.
-- Run as WMS from the project root:  @tests/run_all.sql
-- Both SELECTs right after the install must return "no rows selected".
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON SIZE UNLIMITED

@uninstall.sql
@install.sql

PROMPT ===== Broken objects (expect: no rows selected, twice) =====
SELECT name, type, line, text FROM user_errors;
SELECT object_name, object_type FROM user_objects WHERE status = 'INVALID';

PROMPT ===== Quick data checks =====
SELECT 'INVENTORY rows (expect 30)'  AS check_name, COUNT(*) AS found FROM inventory UNION ALL
SELECT 'STOCK_TRANSACTION rows (>0)',               COUNT(*)          FROM stock_transaction;

PROMPT ===== Tests (run on fresh data, procurement last because it changes stock) =====
@tests/test_master_data.sql
@tests/test_reporting.sql
@tests/test_inventory.sql
@tests/test_procurement.sql

PROMPT ===== run_all finished =====
