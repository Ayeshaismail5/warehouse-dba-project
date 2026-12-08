-- =====================================================================
-- 06_data/master_data.sql                 OWNER: Ayesha Ismail
-- Sample (fictional) data for the master and procurement tables.
-- ID ranges (agreed contract):
--   categories 1-8 | products 101-130 | suppliers 201-206
--   warehouses 1-3 | employees 1001-1010 | purchase orders 5001-5005
-- =====================================================================

-- CATEGORY
INSERT INTO category VALUES (1, 'Electronics');
INSERT INTO category VALUES (2, 'Groceries');
INSERT INTO category VALUES (3, 'Clothing');
INSERT INTO category VALUES (4, 'Furniture');
INSERT INTO category VALUES (5, 'Stationery');
INSERT INTO category VALUES (6, 'Hardware');
INSERT INTO category VALUES (7, 'Medical Supplies');
INSERT INTO category VALUES (8, 'Beverages');

-- WAREHOUSE
INSERT INTO warehouse VALUES (1, 'Karachi Central Warehouse',  'Plot 12, SITE Industrial Area', 'Karachi');
INSERT INTO warehouse VALUES (2, 'Lahore Distribution Center', 'Sundar Industrial Estate',      'Lahore');
INSERT INTO warehouse VALUES (3, 'Islamabad Regional Depot',   'I-9 Industrial Area',           'Islamabad');

-- SUPPLIER
INSERT INTO supplier VALUES (201, 'Karachi Electronics Traders',  '021-3555-0101', 'sales@ket.example.com',        'Saddar, Karachi');
INSERT INTO supplier VALUES (202, 'Al-Madina Food Suppliers',     '042-3555-0102', 'orders@almadina.example.com',  'Badami Bagh, Lahore');
INSERT INTO supplier VALUES (203, 'Fashion Hub Textiles',         '041-3555-0103', 'info@fashionhub.example.com',  'Susan Road, Faisalabad');
INSERT INTO supplier VALUES (204, 'Urban Furniture Works',        '042-3555-0104', 'sales@urbanfw.example.com',    'Multan Road, Lahore');
INSERT INTO supplier VALUES (205, 'Paper Plus Stationers',        '051-3555-0105', 'orders@paperplus.example.com', 'Blue Area, Islamabad');
INSERT INTO supplier VALUES (206, 'National Hardware and Medical','021-3555-0106', 'care@nhm.example.com',         'Korangi, Karachi');

-- EMPLOYEE  (role: ADMIN / INVENTORY_MANAGER / WAREHOUSE_STAFF)
INSERT INTO employee VALUES (1001, 'Ahmed Raza',      'ADMIN',             1, 'ahmed.raza@smartwms.example.com',   DATE '2022-03-01');
INSERT INTO employee VALUES (1002, 'Sana Malik',      'INVENTORY_MANAGER', 1, 'sana.malik@smartwms.example.com',   DATE '2022-06-15');
INSERT INTO employee VALUES (1003, 'Bilal Khan',      'WAREHOUSE_STAFF',   1, 'bilal.khan@smartwms.example.com',   DATE '2023-01-10');
INSERT INTO employee VALUES (1004, 'Hira Siddiqui',   'WAREHOUSE_STAFF',   1, 'hira.siddiqui@smartwms.example.com',DATE '2023-04-20');
INSERT INTO employee VALUES (1005, 'Usman Ghani',     'INVENTORY_MANAGER', 2, 'usman.ghani@smartwms.example.com',  DATE '2022-08-05');
INSERT INTO employee VALUES (1006, 'Maryam Aslam',    'INVENTORY_MANAGER', 2, 'maryam.aslam@smartwms.example.com', DATE '2023-02-14');
INSERT INTO employee VALUES (1007, 'Faisal Mehmood',  'WAREHOUSE_STAFF',   2, 'faisal.mehmood@smartwms.example.com',DATE '2023-09-01');
INSERT INTO employee VALUES (1008, 'Zainab Tariq',    'INVENTORY_MANAGER', 3, 'zainab.tariq@smartwms.example.com', DATE '2022-11-11');
INSERT INTO employee VALUES (1009, 'Hassan Javed',    'WAREHOUSE_STAFF',   3, 'hassan.javed@smartwms.example.com', DATE '2024-01-08');
INSERT INTO employee VALUES (1010, 'Noor Fatima',     'ADMIN',             3, 'noor.fatima@smartwms.example.com',  DATE '2022-05-30');

-- PRODUCT (id, name, category, unit_price, description, min_stock_level)
INSERT INTO product VALUES (101, 'LED Monitor 24 inch',        1, 38000, 'Full HD LED monitor',                 10);
INSERT INTO product VALUES (102, 'Wireless Mouse',             1,  1800, '2.4GHz optical wireless mouse',       30);
INSERT INTO product VALUES (103, 'Mechanical Keyboard',        1,  7500, 'Backlit mechanical keyboard',         15);
INSERT INTO product VALUES (104, 'USB-C Charger 65W',          1,  3200, 'Fast charger for laptops and phones', 25);
INSERT INTO product VALUES (105, 'Basmati Rice 5kg',           2,  1650, 'Premium long grain rice',             50);
INSERT INTO product VALUES (106, 'Cooking Oil 5L',             2,  3100, 'Refined cooking oil',                 40);
INSERT INTO product VALUES (107, 'Sugar 1kg',                  2,   170, 'Refined white sugar',                100);
INSERT INTO product VALUES (108, 'Tea Pack 950g',              2,  1450, 'Black tea leaves',                    40);
INSERT INTO product VALUES (109, 'Cotton T-Shirt',             3,  1200, '100% cotton, assorted sizes',         50);
INSERT INTO product VALUES (110, 'Denim Jeans',                3,  3500, 'Regular fit denim',                   30);
INSERT INTO product VALUES (111, 'Winter Jacket',              3,  6500, 'Insulated winter jacket',             15);
INSERT INTO product VALUES (112, 'Work Gloves',                3,   450, 'Heavy duty work gloves',              40);
INSERT INTO product VALUES (113, 'Office Chair',               4, 14500, 'Ergonomic office chair',              10);
INSERT INTO product VALUES (114, 'Study Desk',                 4, 18000, 'Wooden study desk',                   8);
INSERT INTO product VALUES (115, 'Steel Shelf Unit',           4,  9500, '5-tier steel shelving unit',          10);
INSERT INTO product VALUES (116, 'A4 Paper Ream',              5,  1250, '500 sheets, 80gsm',                   60);
INSERT INTO product VALUES (117, 'Ballpoint Pens Box',         5,   600, 'Box of 50 blue pens',                 40);
INSERT INTO product VALUES (118, 'Heavy Duty Stapler',         5,   850, 'Metal office stapler',                20);
INSERT INTO product VALUES (119, 'File Folders Pack',          5,   700, 'Pack of 20 file folders',             30);
INSERT INTO product VALUES (120, 'Cordless Drill',             6, 12500, '18V cordless drill with battery',     10);
INSERT INTO product VALUES (121, 'Hammer',                     6,   950, 'Steel claw hammer',                   20);
INSERT INTO product VALUES (122, 'Screwdriver Set',            6,  1800, '24-piece screwdriver set',            20);
INSERT INTO product VALUES (123, 'Safety Helmet',              6,  1100, 'Industrial safety helmet',            25);
INSERT INTO product VALUES (124, 'Surgical Masks Box',         7,   500, 'Box of 50 disposable masks',          60);
INSERT INTO product VALUES (125, 'Hand Sanitizer 500ml',       7,   450, 'Alcohol based sanitizer',             50);
INSERT INTO product VALUES (126, 'First Aid Kit',              7,  2800, 'Wall mount first aid kit',            15);
INSERT INTO product VALUES (127, 'Digital Thermometer',        7,  1500, 'Infrared digital thermometer',        20);
INSERT INTO product VALUES (128, 'Mineral Water 1.5L Pack',    8,   900, 'Pack of 6 bottles',                   80);
INSERT INTO product VALUES (129, 'Orange Juice 1L Pack',       8,  1400, 'Pack of 6 cartons',                   40);
INSERT INTO product VALUES (130, 'Cola 345ml Pack',            8,  1100, 'Pack of 12 cans',                     60);

-- PURCHASE_ORDER (all PENDING so receive_stock can be demonstrated)
INSERT INTO purchase_order VALUES (5001, 201, 1, 1002, DATE '2026-11-02', 'PENDING');
INSERT INTO purchase_order VALUES (5002, 202, 2, 1005, DATE '2026-11-05', 'PENDING');
INSERT INTO purchase_order VALUES (5003, 203, 1, 1003, DATE '2026-11-09', 'PENDING');
INSERT INTO purchase_order VALUES (5004, 204, 3, 1008, DATE '2026-11-12', 'PENDING');
INSERT INTO purchase_order VALUES (5005, 205, 2, 1006, DATE '2026-11-15', 'PENDING');

-- PURCHASE_DETAILS (po_id, product_id, quantity, unit_cost, received_qty)
INSERT INTO purchase_details VALUES (5001, 101,  20, 34000, 0);
INSERT INTO purchase_details VALUES (5001, 102, 100,  1500, 0);
INSERT INTO purchase_details VALUES (5001, 103,  40,  6500, 0);

INSERT INTO purchase_details VALUES (5002, 105, 200,  1500, 0);
INSERT INTO purchase_details VALUES (5002, 106, 150,  2800, 0);
INSERT INTO purchase_details VALUES (5002, 107, 300,   150, 0);
INSERT INTO purchase_details VALUES (5002, 108, 120,  1300, 0);

INSERT INTO purchase_details VALUES (5003, 109, 150,   950, 0);
INSERT INTO purchase_details VALUES (5003, 110,  80,  3000, 0);
INSERT INTO purchase_details VALUES (5003, 111,  40,  5800, 0);

INSERT INTO purchase_details VALUES (5004, 113,  30, 12500, 0);
INSERT INTO purchase_details VALUES (5004, 114,  20, 15500, 0);
INSERT INTO purchase_details VALUES (5004, 115,  25,  8200, 0);

INSERT INTO purchase_details VALUES (5005, 116, 200,  1050, 0);
INSERT INTO purchase_details VALUES (5005, 117, 150,   480, 0);
INSERT INTO purchase_details VALUES (5005, 119, 100,   560, 0);

COMMIT;

PROMPT Master data loaded.
