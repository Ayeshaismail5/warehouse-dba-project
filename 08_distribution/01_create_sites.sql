-- =====================================================================
-- 08_distribution/01_create_sites.sql     OWNER: Ayesha Ismail
-- Run ONCE as SYSTEM:  sqlplus system/<password>@localhost:1521/XEPDB1
--                      SQL> @08_distribution/01_create_sites.sql
-- Simulates three warehouse "sites" as three schemas. Each site holds the
-- horizontal fragment of INVENTORY for its own warehouse:
--   WMS_KHI -> warehouse 1 (Karachi)   WMS_LHE -> warehouse 2 (Lahore)
--   WMS_ISB -> warehouse 3 (Islamabad)
-- The CHECK constraint on each fragment is its fragmentation predicate.
-- =====================================================================
SET ECHO ON
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET CONTAINER = XEPDB1;

CREATE USER wms_khi IDENTIFIED BY khi123 DEFAULT TABLESPACE users TEMPORARY TABLESPACE temp QUOTA UNLIMITED ON users;
CREATE USER wms_lhe IDENTIFIED BY lhe123 DEFAULT TABLESPACE users TEMPORARY TABLESPACE temp QUOTA UNLIMITED ON users;
CREATE USER wms_isb IDENTIFIED BY isb123 DEFAULT TABLESPACE users TEMPORARY TABLESPACE temp QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE TO wms_khi, wms_lhe, wms_isb;

CREATE TABLE wms_khi.inventory_frag (
  product_id   NUMBER(8)  NOT NULL,
  warehouse_id NUMBER(4)  NOT NULL,
  quantity     NUMBER(10) DEFAULT 0 NOT NULL,
  last_updated DATE       DEFAULT SYSDATE,
  CONSTRAINT pk_inv_khi PRIMARY KEY (product_id, warehouse_id),
  CONSTRAINT ck_inv_khi_site CHECK (warehouse_id = 1),
  CONSTRAINT ck_inv_khi_qty  CHECK (quantity >= 0)
);

CREATE TABLE wms_lhe.inventory_frag (
  product_id   NUMBER(8)  NOT NULL,
  warehouse_id NUMBER(4)  NOT NULL,
  quantity     NUMBER(10) DEFAULT 0 NOT NULL,
  last_updated DATE       DEFAULT SYSDATE,
  CONSTRAINT pk_inv_lhe PRIMARY KEY (product_id, warehouse_id),
  CONSTRAINT ck_inv_lhe_site CHECK (warehouse_id = 2),
  CONSTRAINT ck_inv_lhe_qty  CHECK (quantity >= 0)
);

CREATE TABLE wms_isb.inventory_frag (
  product_id   NUMBER(8)  NOT NULL,
  warehouse_id NUMBER(4)  NOT NULL,
  quantity     NUMBER(10) DEFAULT 0 NOT NULL,
  last_updated DATE       DEFAULT SYSDATE,
  CONSTRAINT pk_inv_isb PRIMARY KEY (product_id, warehouse_id),
  CONSTRAINT ck_inv_isb_site CHECK (warehouse_id = 3),
  CONSTRAINT ck_inv_isb_qty  CHECK (quantity >= 0)
);

PROMPT Three site schemas and their INVENTORY_FRAG tables created.
