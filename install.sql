-- =====================================================================
-- install.sql   Smart Warehouse and Supply Chain Management System
-- Run from the PROJECT ROOT FOLDER, connected as WMS:
--   cd C:\warehouse-dba-project
--   sqlplus wms/wms123@localhost:1521/XEPDB1
--   SQL> @install.sql
-- Order matters: tables first, then data, then code.
-- =====================================================================
SET DEFINE OFF
SET SQLBLANKLINES ON
SET SERVEROUTPUT ON SIZE UNLIMITED
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR CONTINUE
SPOOL logs/install.log

PROMPT ===== 1. Master data tables (Ismail) =====
@01_master_data/create_tables.sql

PROMPT ===== 2. Inventory + stock transaction tables =====
-- TEMPORARY stand-ins so PKG_PROCUREMENT compiles. Replace each line with the real script when it exists:
@02_inventory_ops/create_tables.sql
-- TAHIR: replace the line above with  @02_inventory_ops/create_tables.sql
@03_reporting_admin/create_stock_transaction.sql
-- TOOBA: replace the line above with  @03_reporting_admin/create_stock_transaction.sql   (must create SEQ_STOCK_TXN)

PROMPT ===== 3. Sample data =====
@06_data/master_data.sql
@06_data/inventory_data.sql                                (Tahir)
-- @06_data/history_data.sql                                  (Tooba)

PROMPT ===== 4. Packages =====
@04_packages/pkg_procurement.sql
@04_packages/pkg_inventory.sql                             (Tahir)
-- @04_packages/pkg_reports.sql                               (Tooba)

PROMPT ===== 5. Triggers =====
@05_triggers/ismail_triggers.sql
@05_triggers/tahir_triggers.sql                            (Tahir)

PROMPT ===== 6. Views =====
@01_master_data/ismail_reports.sql
-- @03_reporting_admin/views.sql                              (Tooba)

SPOOL OFF
PROMPT Install finished. Check logs/install.log for any errors (ORA- messages).
-- Distributed part (fragmentation / replication) is run separately, see 08_distribution/
