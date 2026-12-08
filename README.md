# Smart Warehouse and Supply Chain Management System
Database Administration Lab, Fall-2026, Bahria University Karachi. Oracle 21c XE, SQL*Plus.

## Run (from this folder)
1. As SYSTEM, once: `@00_setup/create_user.sql`
2. As WMS: `@install.sql`
3. Tests: `@tests/test_master_data.sql`, `@tests/test_procurement.sql`
4. Query showcase: `@01_master_data/queries.sql`
5. Distribution (needs INVENTORY rows): as SYSTEM `@08_distribution/01_create_sites.sql`,
   then as WMS `@08_distribution/02_fragmentation.sql` and `@08_distribution/03_replication.sql`
6. Rebuild from scratch: `@uninstall.sql` then `@install.sql`

## Folders
| Folder | Owner |
|---|---|
| 01_master_data, 08_distribution | Ismail |
| 02_inventory_ops | Tahir |
| 03_reporting_admin, 07_security_backup | Tooba |
| 04_packages, 05_triggers, 06_data | each owner adds their own files |
| dev_stubs | TEMPORARY stand-ins for INVENTORY (Tahir) and STOCK_TRANSACTION (Tooba); delete each when the real table script exists |
