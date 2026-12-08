-- =====================================================================
-- 01_master_data/create_tables.sql        OWNER: Ayesha Ismail
-- Master data + procurement tables and sequences.
-- Tables:  CATEGORY, PRODUCT, SUPPLIER, WAREHOUSE, EMPLOYEE,
--          PURCHASE_ORDER, PURCHASE_DETAILS
-- =====================================================================

-- ---------------------------------------------------------------------
-- SEQUENCES (start values are set above the sample-data ID ranges)
-- ---------------------------------------------------------------------
CREATE SEQUENCE seq_category   START WITH 9    INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_product    START WITH 131  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_supplier   START WITH 207  INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_warehouse  START WITH 4    INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_employee   START WITH 1011 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_po         START WITH 5006 INCREMENT BY 1 NOCACHE;

-- ---------------------------------------------------------------------
-- CATEGORY
-- ---------------------------------------------------------------------
CREATE TABLE category (
  category_id    NUMBER(6)     CONSTRAINT pk_category PRIMARY KEY,
  category_name  VARCHAR2(50)  CONSTRAINT nn_category_name NOT NULL
                               CONSTRAINT uq_category_name UNIQUE
);

-- ---------------------------------------------------------------------
-- PRODUCT
-- ---------------------------------------------------------------------
CREATE TABLE product (
  product_id       NUMBER(8)      CONSTRAINT pk_product PRIMARY KEY,
  product_name     VARCHAR2(100)  CONSTRAINT nn_product_name NOT NULL,
  category_id      NUMBER(6)      CONSTRAINT nn_product_category NOT NULL,
  unit_price       NUMBER(10,2)   CONSTRAINT nn_product_price NOT NULL,
  description      VARCHAR2(255),
  min_stock_level  NUMBER(6)      DEFAULT 10 CONSTRAINT nn_product_minstock NOT NULL,
  CONSTRAINT fk_product_category FOREIGN KEY (category_id)
      REFERENCES category (category_id),
  CONSTRAINT ck_product_price    CHECK (unit_price > 0),
  CONSTRAINT ck_product_minstock CHECK (min_stock_level >= 0)
);

-- ---------------------------------------------------------------------
-- SUPPLIER
-- ---------------------------------------------------------------------
CREATE TABLE supplier (
  supplier_id    NUMBER(6)      CONSTRAINT pk_supplier PRIMARY KEY,
  supplier_name  VARCHAR2(100)  CONSTRAINT nn_supplier_name NOT NULL,
  contact_no     VARCHAR2(20),
  email          VARCHAR2(100)  CONSTRAINT uq_supplier_email UNIQUE,
  address        VARCHAR2(200)
);

-- ---------------------------------------------------------------------
-- WAREHOUSE
-- ---------------------------------------------------------------------
CREATE TABLE warehouse (
  warehouse_id    NUMBER(4)      CONSTRAINT pk_warehouse PRIMARY KEY,
  warehouse_name  VARCHAR2(100)  CONSTRAINT nn_warehouse_name NOT NULL
                                 CONSTRAINT uq_warehouse_name UNIQUE,
  address         VARCHAR2(200),
  city            VARCHAR2(50)   CONSTRAINT nn_warehouse_city NOT NULL
);

-- ---------------------------------------------------------------------
-- EMPLOYEE
-- ---------------------------------------------------------------------
CREATE TABLE employee (
  employee_id   NUMBER(6)      CONSTRAINT pk_employee PRIMARY KEY,
  emp_name      VARCHAR2(100)  CONSTRAINT nn_emp_name NOT NULL,
  role          VARCHAR2(30)   CONSTRAINT nn_emp_role NOT NULL,
  warehouse_id  NUMBER(4)      CONSTRAINT nn_emp_warehouse NOT NULL,
  email         VARCHAR2(100)  CONSTRAINT uq_emp_email UNIQUE,
  hire_date     DATE           DEFAULT SYSDATE,
  CONSTRAINT fk_emp_warehouse FOREIGN KEY (warehouse_id)
      REFERENCES warehouse (warehouse_id),
  CONSTRAINT ck_emp_role CHECK (role IN ('ADMIN','INVENTORY_MANAGER','WAREHOUSE_STAFF'))
);

-- ---------------------------------------------------------------------
-- PURCHASE_ORDER
-- status values: PENDING, PARTIAL, RECEIVED, CANCELLED
-- ---------------------------------------------------------------------
CREATE TABLE purchase_order (
  po_id         NUMBER(8)     CONSTRAINT pk_purchase_order PRIMARY KEY,
  supplier_id   NUMBER(6)     CONSTRAINT nn_po_supplier  NOT NULL,
  warehouse_id  NUMBER(4)     CONSTRAINT nn_po_warehouse NOT NULL,
  employee_id   NUMBER(6)     CONSTRAINT nn_po_employee  NOT NULL,
  order_date    DATE          DEFAULT SYSDATE CONSTRAINT nn_po_date NOT NULL,
  status        VARCHAR2(20)  DEFAULT 'PENDING' CONSTRAINT nn_po_status NOT NULL,
  CONSTRAINT fk_po_supplier  FOREIGN KEY (supplier_id)  REFERENCES supplier  (supplier_id),
  CONSTRAINT fk_po_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id),
  CONSTRAINT fk_po_employee  FOREIGN KEY (employee_id)  REFERENCES employee  (employee_id),
  CONSTRAINT ck_po_status CHECK (status IN ('PENDING','PARTIAL','RECEIVED','CANCELLED'))
);

-- ---------------------------------------------------------------------
-- PURCHASE_DETAILS  (one row per product on a purchase order)
-- ---------------------------------------------------------------------
CREATE TABLE purchase_details (
  po_id         NUMBER(8)     CONSTRAINT nn_pd_po      NOT NULL,
  product_id    NUMBER(8)     CONSTRAINT nn_pd_product NOT NULL,
  quantity      NUMBER(8)     CONSTRAINT nn_pd_qty     NOT NULL,
  unit_cost     NUMBER(10,2)  CONSTRAINT nn_pd_cost    NOT NULL,
  received_qty  NUMBER(8)     DEFAULT 0 CONSTRAINT nn_pd_received NOT NULL,
  CONSTRAINT pk_purchase_details PRIMARY KEY (po_id, product_id),
  CONSTRAINT fk_pd_po      FOREIGN KEY (po_id)      REFERENCES purchase_order (po_id),
  CONSTRAINT fk_pd_product FOREIGN KEY (product_id) REFERENCES product (product_id),
  CONSTRAINT ck_pd_qty      CHECK (quantity > 0),
  CONSTRAINT ck_pd_cost     CHECK (unit_cost > 0),
  CONSTRAINT ck_pd_received CHECK (received_qty >= 0 AND received_qty <= quantity)
);

-- ---------------------------------------------------------------------
-- INDEXES on foreign keys (faster joins and reports)
-- ---------------------------------------------------------------------
CREATE INDEX idx_product_category ON product (category_id);
CREATE INDEX idx_emp_warehouse    ON employee (warehouse_id);
CREATE INDEX idx_po_supplier      ON purchase_order (supplier_id);
CREATE INDEX idx_po_warehouse     ON purchase_order (warehouse_id);
CREATE INDEX idx_po_employee      ON purchase_order (employee_id);
CREATE INDEX idx_pd_product       ON purchase_details (product_id);

PROMPT Master data tables created.
