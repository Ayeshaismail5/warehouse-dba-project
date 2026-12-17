-- =====================================================================
-- uninstall.sql   Removes all project objects so install.sql can be re-run.
-- Run connected as WMS from the project root:  @uninstall.sql
-- Drops children before parents. Errors for missing objects are ignored.
-- Teammates: add your own DROP statements ABOVE the Ismail block.
-- =====================================================================
SET ECHO ON
WHENEVER SQLERROR CONTINUE

-- ---- (Tooba) materialized views, views, STOCK_TRANSACTION ----

DROP PACKAGE pkg_reports;
DROP MATERIALIZED VIEW mv_most_dispatched;
DROP MATERIALIZED VIEW mv_inventory_summary;
DROP VIEW v_most_dispatched_products;
DROP VIEW v_incoming_vs_outgoing;
DROP VIEW v_warehouse_inventory_summary;
DROP VIEW v_products_per_warehouse;


-- ---- (Tahir) triggers, packages, STOCK_TRANSFER, STOCK_DISPATCH, INVENTORY, AUDIT_LOG ----
DROP TRIGGER trg_inv_block_negative;
DROP TRIGGER trg_inv_low_stock;
DROP TRIGGER trg_audit_product;
DROP TRIGGER trg_audit_inventory;
DROP PACKAGE pkg_inventory;
DROP TABLE stock_transfer CASCADE CONSTRAINTS;
DROP TABLE stock_dispatch CASCADE CONSTRAINTS;
DROP TABLE audit_log      CASCADE CONSTRAINTS;
DROP TABLE inventory      CASCADE CONSTRAINTS;
DROP SEQUENCE seq_transfer;
DROP SEQUENCE seq_dispatch;
DROP SEQUENCE seq_audit;

-- ---- Ismail: distribution objects ----
DROP MATERIALIZED VIEW mv_inv_khi_replica;
DROP VIEW inventory_global;
DROP DATABASE LINK lnk_khi;
DROP DATABASE LINK lnk_lhe;
DROP DATABASE LINK lnk_isb;

-- ---- Ismail: views, package ----
DROP VIEW v_incoming_stock_report;
DROP VIEW v_supplier_purchase_report;
DROP PACKAGE pkg_procurement;

-- ---- stand-in tables (owned by Tooba once merged) ----
DROP TABLE stock_transaction CASCADE CONSTRAINTS;
DROP SEQUENCE seq_stock_txn;

-- ---- Ismail: procurement and master data ----
DROP TABLE purchase_details CASCADE CONSTRAINTS;
DROP TABLE purchase_order   CASCADE CONSTRAINTS;
DROP TABLE employee         CASCADE CONSTRAINTS;
DROP TABLE warehouse        CASCADE CONSTRAINTS;
DROP TABLE supplier         CASCADE CONSTRAINTS;
DROP TABLE product          CASCADE CONSTRAINTS;
DROP TABLE category         CASCADE CONSTRAINTS;

DROP SEQUENCE seq_po;
DROP SEQUENCE seq_employee;
DROP SEQUENCE seq_warehouse;
DROP SEQUENCE seq_supplier;
DROP SEQUENCE seq_product;
DROP SEQUENCE seq_category;

PROMPT Uninstall finished.