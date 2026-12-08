# Part 2: Inventory Operations, Stock Movements & Database Auditing
**Owner:** Ayesha Tahir (`Ayesha_tahir` branch)

## 1. Schema Design (`02_inventory_ops/create_tables.sql`)
* **`INVENTORY`**: Composite primary key `(product_id, warehouse_id)` tracking current stock (`quantity >= 0`) and `min_stock_level` across warehouses.
* **`STOCK_DISPATCH`**: Logs outbound stock dispatches with foreign keys to `PRODUCT`, `WAREHOUSE`, and `EMPLOYEE`.
* **`STOCK_TRANSFER`**: Logs inter-warehouse stock movements with a `CHECK (from_warehouse_id <> to_warehouse_id)` constraint to prevent self-transfers.
* **`AUDIT_LOG`**: Stores historical change records (`table_name`, `operation`, `record_id`, `old_value`, `new_value`, `changed_by`, `change_date`).

## 2. PL/SQL Package (`04_packages/pkg_inventory.sql`)
* **Error Code Range:** `-20100` to `-20199` (`-20100` invalid quantity, `-20101` insufficient dispatch stock, `-20102` identical source/destination warehouse, `-20103` insufficient transfer stock, `-20104` negative stock blocked).
* **`get_stock(product_id, warehouse_id)`**: Function returning current available stock (returns `0` if no row exists).
* **`dispatch_stock`**: Validates available stock, deducts quantity directly from `INVENTORY`, inserts a record into `STOCK_DISPATCH`, logs a `DISPATCH` movement in `STOCK_TRANSACTION`, and commits.
* **`transfer_stock`**: Uses `SAVEPOINT before_transfer` to ensure atomicity across two warehouses—deducting from the source (`TRANSFER_OUT`), merging into the destination (`TRANSFER_IN`), recording in `STOCK_TRANSFER`, and rolling back to the savepoint on any exception.
* **`check_low_stock`**: Iterates over `INVENTORY` joined with `PRODUCT` and `WAREHOUSE` to alert items below `min_stock_level`.

## 3. Triggers & Mutating Table Avoidance (`05_triggers/tahir_triggers.sql`)
* **Single-Writer Rule:** Only procedures modify `INVENTORY` quantities; triggers never update stock counts to prevent double-counting.
* **Avoiding `ORA-04091` (Mutating Table Error):** `TRG_INV_LOW_STOCK` and `TRG_INV_BLOCK_NEGATIVE` inspect only `:NEW` and `:OLD` row values without issuing `SELECT` queries against `INVENTORY`.
* **Database Auditing:** `TRG_AUDIT_PRODUCT` and `TRG_AUDIT_INVENTORY` capture `INSERT`, `UPDATE`, and `DELETE` events with `USER` and `SYSDATE` into `AUDIT_LOG`.

## 4. Verification & Evidence
* Full test suite executed via `@tests/test_inventory.sql` with output spooled to `logs/test_inventory.log`.
* Verified custom error handling (`ORA-20101`, `ORA-20102`, `ORA-20104`), low-stock trigger alerts, `AUDIT_LOG` entries, Low-Stock Report, and Stock Transfer History Report.