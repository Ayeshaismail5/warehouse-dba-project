-- =====================================================================
-- 04_packages/pkg_reports.sql                       OWNER: Tooba
-- Exposes reporting views and materialized view refresh procedure
-- Error codes used: -20200 to -20299
-- =====================================================================

CREATE OR REPLACE PACKAGE pkg_reports AS
  PROCEDURE show_warehouse_summary;
  PROCEDURE show_incoming_vs_outgoing;
  PROCEDURE show_most_dispatched (p_min_qty IN NUMBER DEFAULT 1);
  PROCEDURE refresh_all_mviews;
END pkg_reports;
/
SHOW ERRORS

CREATE OR REPLACE PACKAGE BODY pkg_reports AS

  PROCEDURE show_warehouse_summary IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('=== WAREHOUSE INVENTORY SUMMARY ===');
    FOR r IN (SELECT warehouse_name, sku_count, total_quantity, avg_stock_qty, min_stock_qty, max_stock_qty, total_stock_value
              FROM   v_warehouse_inventory_summary
              ORDER  BY warehouse_id)
    LOOP
      DBMS_OUTPUT.PUT_LINE(RPAD(r.warehouse_name, 28) || ' | SKUs: ' || LPAD(r.sku_count, 3) ||
                           ' | Total Qty: ' || LPAD(r.total_quantity, 5) ||
                           ' | Avg: ' || LPAD(r.avg_stock_qty, 6) ||
                           ' | Min/Max: ' || r.min_stock_qty || '/' || r.max_stock_qty ||
                           ' | Value: ' || TO_CHAR(r.total_stock_value, 'FM999,999,990'));
    END LOOP;
  END show_warehouse_summary;

  PROCEDURE show_incoming_vs_outgoing IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('=== INCOMING VS OUTGOING STOCK ===');
    FOR r IN (SELECT warehouse_name, total_incoming, total_outgoing, net_movement
              FROM   v_incoming_vs_outgoing
              ORDER  BY warehouse_id)
    LOOP
      DBMS_OUTPUT.PUT_LINE(RPAD(r.warehouse_name, 28) ||
                           ' | In: ' || LPAD(r.total_incoming, 5) ||
                           ' | Out: ' || LPAD(r.total_outgoing, 5) ||
                           ' | Net: ' || LPAD(r.net_movement, 5));
    END LOOP;
  END show_incoming_vs_outgoing;

  PROCEDURE show_most_dispatched (p_min_qty IN NUMBER DEFAULT 1) IS
  BEGIN
    IF p_min_qty IS NULL OR p_min_qty < 0 THEN
      RAISE_APPLICATION_ERROR(-20200, 'Minimum dispatch quantity cannot be negative');
    END IF;

    DBMS_OUTPUT.PUT_LINE('=== MOST DISPATCHED PRODUCTS (Min Qty >= ' || p_min_qty || ') ===');
    FOR r IN (SELECT product_name, dispatch_events, total_dispatched_qty
              FROM   mv_most_dispatched
              WHERE  total_dispatched_qty >= p_min_qty
              ORDER  BY total_dispatched_qty DESC)
    LOOP
      DBMS_OUTPUT.PUT_LINE(RPAD(r.product_name, 28) ||
                           ' | Events: ' || LPAD(r.dispatch_events, 3) ||
                           ' | Total Qty: ' || LPAD(r.total_dispatched_qty, 5));
    END LOOP;
  END show_most_dispatched;

  PROCEDURE refresh_all_mviews IS
  BEGIN
    DBMS_MVIEW.REFRESH('MV_INVENTORY_SUMMARY', 'C');
    DBMS_MVIEW.REFRESH('MV_MOST_DISPATCHED',   'C');
    DBMS_OUTPUT.PUT_LINE('Materialized views refreshed successfully.');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20201, 'Failed to refresh materialized views: ' || SQLERRM);
  END refresh_all_mviews;

END pkg_reports;
/
SHOW ERRORS
