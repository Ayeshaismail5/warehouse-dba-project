-- =====================================================================
-- 08_distribution/03_replication.sql      OWNER: Ayesha Ismail
-- Run as WMS after 02_fragmentation.sql.
-- Replication: a read-only copy (materialized view) of the Karachi fragment is kept
-- at the head office schema (WMS) and refreshed on demand.
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 100
COLUMN mview_name FORMAT A24
WHENEVER SQLERROR CONTINUE
SPOOL logs/replication.log

PROMPT === 1. Create the replica
CREATE MATERIALIZED VIEW mv_inv_khi_replica
  BUILD IMMEDIATE
  REFRESH COMPLETE ON DEMAND
  AS SELECT product_id, warehouse_id, quantity, last_updated FROM inventory_frag@lnk_khi;

PROMPT === 2. Replica and master hold the same rows
SELECT COUNT(*) AS replica_rows FROM mv_inv_khi_replica;
SELECT COUNT(*) AS master_rows  FROM inventory_frag@lnk_khi;

PROMPT === 3. Change the master at the Karachi site (add 100 units to the first product)
UPDATE inventory_frag@lnk_khi
SET    quantity = quantity + 100
WHERE  product_id = (SELECT MIN(product_id) FROM inventory_frag@lnk_khi);
COMMIT;

PROMPT === 4. Replica is now STALE (quantities differ for that product)
SELECT m.product_id, m.quantity AS master_qty, r.quantity AS replica_qty
FROM   inventory_frag@lnk_khi m JOIN mv_inv_khi_replica r ON r.product_id = m.product_id
WHERE  m.quantity <> r.quantity;

PROMPT === 5. Refresh the replica (C = complete refresh)
EXEC DBMS_MVIEW.REFRESH('MV_INV_KHI_REPLICA', 'C');

PROMPT === 6. Replica now matches the master again (no rows expected)
SELECT m.product_id, m.quantity AS master_qty, r.quantity AS replica_qty
FROM   inventory_frag@lnk_khi m JOIN mv_inv_khi_replica r ON r.product_id = m.product_id
WHERE  m.quantity <> r.quantity;

PROMPT === 7. Last refresh time
SELECT mview_name, refresh_method, last_refresh_date FROM user_mviews;

PROMPT === 8. Undo the demo change at the master and refresh again
UPDATE inventory_frag@lnk_khi
SET    quantity = quantity - 100
WHERE  product_id = (SELECT MIN(product_id) FROM inventory_frag@lnk_khi);
COMMIT;
EXEC DBMS_MVIEW.REFRESH('MV_INV_KHI_REPLICA', 'C');

SPOOL OFF
