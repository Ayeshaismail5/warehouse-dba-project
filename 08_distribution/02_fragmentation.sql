-- =====================================================================
-- 08_distribution/02_fragmentation.sql    OWNER: Ayesha Ismail
-- Run as WMS AFTER 01_create_sites.sql and AFTER INVENTORY has some rows
-- (for example after tests/test_procurement.sql).
--   @08_distribution/02_fragmentation.sql
-- Shows: horizontal fragmentation, allocation to sites (via database links)
-- and reconstruction of the global table with a UNION ALL view.
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
COLUMN product_name FORMAT A28
WHENEVER SQLERROR CONTINUE
SPOOL logs/fragmentation.log

PROMPT === 1. Database links to the three sites (loopback on this database)
CREATE DATABASE LINK lnk_khi CONNECT TO wms_khi IDENTIFIED BY khi123 USING 'localhost:1521/XEPDB1';
CREATE DATABASE LINK lnk_lhe CONNECT TO wms_lhe IDENTIFIED BY lhe123 USING 'localhost:1521/XEPDB1';
CREATE DATABASE LINK lnk_isb CONNECT TO wms_isb IDENTIFIED BY isb123 USING 'localhost:1521/XEPDB1';

PROMPT === 2. Test the links (each should return 1 row)
SELECT 'KHI' AS site, COUNT(*) FROM dual@lnk_khi;
SELECT 'LHE' AS site, COUNT(*) FROM dual@lnk_lhe;
SELECT 'ISB' AS site, COUNT(*) FROM dual@lnk_isb;

PROMPT === 3. Fragment and allocate: each warehouse's rows go to its own site
DELETE FROM inventory_frag@lnk_khi;
COMMIT;
DELETE FROM inventory_frag@lnk_lhe;
COMMIT;
DELETE FROM inventory_frag@lnk_isb;
COMMIT;

INSERT INTO inventory_frag@lnk_khi (product_id, warehouse_id, quantity, last_updated)
  SELECT product_id, warehouse_id, quantity, last_updated FROM inventory WHERE warehouse_id = 1;
COMMIT;
INSERT INTO inventory_frag@lnk_lhe (product_id, warehouse_id, quantity, last_updated)
  SELECT product_id, warehouse_id, quantity, last_updated FROM inventory WHERE warehouse_id = 2;
COMMIT;
INSERT INTO inventory_frag@lnk_isb (product_id, warehouse_id, quantity, last_updated)
  SELECT product_id, warehouse_id, quantity, last_updated FROM inventory WHERE warehouse_id = 3;
COMMIT;

PROMPT === 4. Global view = reconstruction of INVENTORY from the fragments
CREATE OR REPLACE VIEW inventory_global AS
  SELECT 'KHI' AS site, product_id, warehouse_id, quantity, last_updated FROM inventory_frag@lnk_khi
  UNION ALL
  SELECT 'LHE', product_id, warehouse_id, quantity, last_updated FROM inventory_frag@lnk_lhe
  UNION ALL
  SELECT 'ISB', product_id, warehouse_id, quantity, last_updated FROM inventory_frag@lnk_isb;

PROMPT === 5. Rows per site
SELECT site, COUNT(*) AS rows_at_site, SUM(quantity) AS units FROM inventory_global GROUP BY site ORDER BY site;

PROMPT === 6. Correctness check: both queries below must return NO ROWS
SELECT product_id, warehouse_id, quantity FROM inventory
MINUS
SELECT product_id, warehouse_id, quantity FROM inventory_global;

SELECT product_id, warehouse_id, quantity FROM inventory_global
MINUS
SELECT product_id, warehouse_id, quantity FROM inventory;

PROMPT === 7. Fragmentation predicate at work: wrong warehouse for a site is rejected
BEGIN
  INSERT INTO inventory_frag@lnk_khi (product_id, warehouse_id, quantity) VALUES (101, 2, 5);
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT === 8. Distributed query: local PRODUCT joined with data held at the sites
SELECT g.site, p.product_name, g.quantity
FROM   inventory_global g
JOIN   product p ON p.product_id = g.product_id
ORDER  BY g.site, p.product_id;

SPOOL OFF
