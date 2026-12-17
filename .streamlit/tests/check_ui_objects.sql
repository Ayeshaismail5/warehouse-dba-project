-- Run as WMS after install.sql. Shows the real names the UI depends on.
SET LINESIZE 200
SET PAGESIZE 100
COLUMN table_name FORMAT A32
COLUMN column_name FORMAT A30
COLUMN partition_name FORMAT A20
COLUMN procedure_name FORMAT A30

PROMPT === Views and materialized views
SELECT view_name FROM user_views ORDER BY 1;
SELECT mview_name FROM user_mviews ORDER BY 1;

PROMPT === Columns the UI expects (check the names match)
SELECT table_name, column_name FROM user_tab_columns
WHERE  table_name IN ('V_WAREHOUSE_INVENTORY_SUMMARY','V_INCOMING_VS_OUTGOING','MV_MOST_DISPATCHED')
ORDER  BY table_name, column_id;

PROMPT === Partitions of STOCK_TRANSACTION
SELECT partition_name, high_value FROM user_tab_partitions
WHERE  table_name = 'STOCK_TRANSACTION' ORDER BY partition_position;

PROMPT === Procedures in PKG_REPORTS (UI calls REFRESH_ALL_MVIEWS)
SELECT procedure_name FROM user_procedures WHERE object_name = 'PKG_REPORTS' AND procedure_name IS NOT NULL;
