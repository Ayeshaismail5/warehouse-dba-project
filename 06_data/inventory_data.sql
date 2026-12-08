-- =====================================================================
-- 06_data/inventory_data.sql                OWNER: Ayesha Tahir
-- Initial inventory stock across Warehouses 1 (KHI), 2 (LHE), 3 (ISB)
-- =====================================================================

-- Warehouse 1: Karachi Central Warehouse
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (101, 1, 25, 10);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (102, 1, 80, 30);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (103, 1, 12, 15);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (104, 1, 50, 25);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (109, 1, 120, 50);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (110, 1, 60, 30);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (111, 1, 35, 15);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (112, 1, 90, 40);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (128, 1, 150, 80);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (130, 1, 100, 60);

-- Warehouse 2: Lahore Distribution Center
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (105, 2, 140, 50);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (106, 2, 95, 40);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (107, 2, 250, 100);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (108, 2, 30, 40);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (116, 2, 180, 60);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (117, 2, 110, 40);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (118, 2, 45, 20);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (119, 2, 75, 30);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (124, 2, 200, 60);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (125, 2, 130, 50);

-- Warehouse 3: Islamabad Regional Depot
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (113, 3, 22, 10);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (114, 3, 15, 8);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (115, 3, 6, 10);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (120, 3, 28, 10);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (121, 3, 55, 20);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (122, 3, 48, 20);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (123, 3, 65, 25);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (126, 3, 32, 15);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (127, 3, 40, 20);
INSERT INTO inventory (product_id, warehouse_id, quantity, min_stock_level) VALUES (129, 3, 90, 40);

COMMIT;
PROMPT Inventory sample data loaded (30 rows across 3 warehouses).