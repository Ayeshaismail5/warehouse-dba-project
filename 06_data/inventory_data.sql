-- =====================================================================
-- 06_data/inventory_data.sql                OWNER: Ayesha Tahir
-- Initial inventory stock across Warehouses 1 (KHI), 2 (LHE), 3 (ISB)
-- =====================================================================

-- Warehouse 1: Karachi Central Warehouse
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (101, 1, 25);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (102, 1, 80);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (103, 1, 12); -- min in PRODUCT = 15 (low)
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (104, 1, 50);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (109, 1, 120);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (110, 1, 60);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (111, 1, 35);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (112, 1, 90);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (128, 1, 150);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (130, 1, 100);

-- Warehouse 2: Lahore Distribution Center
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (105, 2, 140);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (106, 2, 95);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (107, 2, 250);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (108, 2, 30); -- min in PRODUCT = 40 (low)
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (116, 2, 180);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (117, 2, 110);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (118, 2, 45);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (119, 2, 75);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (124, 2, 200);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (125, 2, 130);

-- Warehouse 3: Islamabad Regional Depot
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (113, 3, 22);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (114, 3, 15);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (115, 3, 6);  -- min in PRODUCT = 10 (low)
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (120, 3, 28);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (121, 3, 55);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (122, 3, 48);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (123, 3, 65);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (126, 3, 32);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (127, 3, 40);
INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES (129, 3, 90);

COMMIT;
PROMPT Inventory sample data loaded (30 rows across 3 warehouses).