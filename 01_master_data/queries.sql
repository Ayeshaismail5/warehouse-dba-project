-- =====================================================================
-- 01_master_data/queries.sql              OWNER: Ayesha Ismail
-- SQL query showcase (joins, subqueries, grouping, set operators, analytics).
-- Run as WMS:  @01_master_data/queries.sql
-- =====================================================================
SET LINESIZE 200
SET PAGESIZE 100
COLUMN product_name   FORMAT A28
COLUMN category_name  FORMAT A18
COLUMN supplier_name  FORMAT A32
COLUMN warehouse_name FORMAT A28
COLUMN emp_name       FORMAT A20
SPOOL logs/queries.log

PROMPT --- Q1. Products with their category (INNER JOIN)
SELECT p.product_id, p.product_name, c.category_name, p.unit_price
FROM   product p JOIN category c ON c.category_id = p.category_id
ORDER  BY c.category_name, p.product_name;

PROMPT --- Q2. Products priced above the average price (subquery)
SELECT product_name, unit_price
FROM   product
WHERE  unit_price > (SELECT AVG(unit_price) FROM product)
ORDER  BY unit_price DESC;

PROMPT --- Q3. Categories with more than 3 products (GROUP BY / HAVING)
SELECT c.category_name, COUNT(*) AS products
FROM   category c JOIN product p ON p.category_id = c.category_id
GROUP  BY c.category_name
HAVING COUNT(*) > 3;

PROMPT --- Q4. Price statistics per category (MIN / MAX / AVG / SUM)
SELECT c.category_name, MIN(p.unit_price) AS cheapest, MAX(p.unit_price) AS dearest,
       ROUND(AVG(p.unit_price), 2) AS avg_price, SUM(p.unit_price) AS price_sum
FROM   category c JOIN product p ON p.category_id = c.category_id
GROUP  BY c.category_name
ORDER  BY avg_price DESC;

PROMPT --- Q5. Employees per warehouse and role
SELECT w.warehouse_name, e.role, COUNT(*) AS employees
FROM   warehouse w JOIN employee e ON e.warehouse_id = w.warehouse_id
GROUP  BY w.warehouse_name, e.role
ORDER  BY w.warehouse_name, e.role;

PROMPT --- Q6. Suppliers with no purchase orders (NOT EXISTS)
SELECT s.supplier_id, s.supplier_name
FROM   supplier s
WHERE  NOT EXISTS (SELECT 1 FROM purchase_order po WHERE po.supplier_id = s.supplier_id);

PROMPT --- Q7. Products never ordered (LEFT JOIN, IS NULL)
SELECT p.product_id, p.product_name
FROM   product p LEFT JOIN purchase_details pd ON pd.product_id = p.product_id
WHERE  pd.product_id IS NULL
ORDER  BY p.product_id;

PROMPT --- Q8. Five most expensive products (top-N)
SELECT product_name, unit_price
FROM   product
ORDER  BY unit_price DESC
FETCH FIRST 5 ROWS ONLY;

PROMPT --- Q9. Price rank inside each category (analytic RANK)
SELECT c.category_name, p.product_name, p.unit_price,
       RANK() OVER (PARTITION BY c.category_name ORDER BY p.unit_price DESC) AS price_rank
FROM   product p JOIN category c ON c.category_id = p.category_id
ORDER  BY c.category_name, price_rank;

PROMPT --- Q10. Purchase orders worth more than the average order (HAVING + subquery)
SELECT po_id, SUM(quantity * unit_cost) AS po_total
FROM   purchase_details
GROUP  BY po_id
HAVING SUM(quantity * unit_cost) > (SELECT AVG(t) FROM (SELECT SUM(quantity * unit_cost) AS t
                                                        FROM purchase_details GROUP BY po_id))
ORDER  BY po_total DESC;

PROMPT --- Q11. Open (PENDING / PARTIAL) order value per warehouse
SELECT w.warehouse_name, COUNT(DISTINCT po.po_id) AS open_orders,
       SUM(pd.quantity * pd.unit_cost) AS open_value
FROM   purchase_order po
JOIN   warehouse w         ON w.warehouse_id = po.warehouse_id
JOIN   purchase_details pd ON pd.po_id = po.po_id
WHERE  po.status IN ('PENDING', 'PARTIAL')
GROUP  BY w.warehouse_name;

PROMPT --- Q12. Price bands (CASE expression)
SELECT product_name, unit_price,
       CASE WHEN unit_price < 1000  THEN 'Budget'
            WHEN unit_price < 5000  THEN 'Standard'
            ELSE 'Premium' END AS price_band
FROM   product
ORDER  BY unit_price;

PROMPT --- Q13. Categories having both premium (>5000) and budget (<1000) products (INTERSECT)
SELECT category_id FROM product WHERE unit_price > 5000
INTERSECT
SELECT category_id FROM product WHERE unit_price < 1000;

PROMPT --- Q14. Employees hired per year (EXTRACT, GROUP BY)
SELECT EXTRACT(YEAR FROM hire_date) AS hire_year, COUNT(*) AS hired
FROM   employee
GROUP  BY EXTRACT(YEAR FROM hire_date)
ORDER  BY hire_year;

PROMPT --- Q15. Supplier-wise purchase report (view)
SELECT * FROM v_supplier_purchase_report ORDER BY order_value DESC;

SPOOL OFF
