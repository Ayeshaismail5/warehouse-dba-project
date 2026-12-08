# Final Schema Contract — Inventory, Movements & Auditing (Part 2)
**Maintained by:** Ayesha Tahir  
**Purpose:** Final locked column names for Tooba's reporting views (`03_reporting_admin/views.sql`) and integration scripts.

## 1. `INVENTORY`
* `product_id` (`NUMBER(8)`, PK, FK -> `PRODUCT.product_id`)
* `warehouse_id` (`NUMBER(4)`, PK, FK -> `WAREHOUSE.warehouse_id`)
* `quantity` (`NUMBER(10)`, `>= 0`)
* `last_updated` (`DATE`)
* *Note:* Low-stock threshold is stored once in `PRODUCT.min_stock_level` (not duplicated in `INVENTORY`).

## 2. `STOCK_DISPATCH`
* `dispatch_id` (`NUMBER(10)`, PK)
* `product_id` (`NUMBER(8)`, FK -> `PRODUCT.product_id`)
* `warehouse_id` (`NUMBER(4)`, FK -> `WAREHOUSE.warehouse_id`)
* `quantity` (`NUMBER(10)`, `> 0`)
* `dispatched_by` (`NUMBER(8)`, FK -> `EMPLOYEE.employee_id`)
* `dispatch_date` (`DATE`)
* `destination` (`VARCHAR2(100)`)

## 3. `STOCK_TRANSFER`
* `transfer_id` (`NUMBER(10)`, PK)
* `product_id` (`NUMBER(8)`, FK -> `PRODUCT.product_id`)
* `from_warehouse_id` (`NUMBER(4)`, FK -> `WAREHOUSE.warehouse_id`)
* `to_warehouse_id` (`NUMBER(4)`, FK -> `WAREHOUSE.warehouse_id`)
* `quantity` (`NUMBER(10)`, `> 0`)
* `transferred_by` (`NUMBER(8)`, FK -> `EMPLOYEE.employee_id`)
* `transfer_date` (`DATE`)

## 4. `AUDIT_LOG`
* `audit_id` (`NUMBER(12)`, PK)
* `table_name` (`VARCHAR2(50)`)
* `operation` (`VARCHAR2(10)` — `'INSERT'`, `'UPDATE'`, `'DELETE'`)
* `record_id` (`VARCHAR2(100)`)
* `old_value` (`VARCHAR2(400)`)
* `new_value` (`VARCHAR2(400)`)
* `changed_by` (`VARCHAR2(100)`)
* `change_date` (`DATE`)