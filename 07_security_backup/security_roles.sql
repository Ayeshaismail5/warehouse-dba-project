-- =====================================================================
-- 07_security_backup/security_roles.sql             OWNER: Tooba
-- Run as SYSTEM on XEPDB1
-- Roles: WH_ADMIN, INV_MANAGER, WH_EMPLOYEE + demo users
-- =====================================================================

CREATE ROLE wh_admin;
CREATE ROLE inv_manager;
CREATE ROLE wh_employee;

-- WH_ADMIN: full access on WMS tables and reports
GRANT ALL ON wms.inventory         TO wh_admin;
GRANT ALL ON wms.stock_dispatch    TO wh_admin;
GRANT ALL ON wms.stock_transfer    TO wh_admin;
GRANT ALL ON wms.stock_transaction TO wh_admin;
GRANT EXECUTE ON wms.pkg_reports   TO wh_admin;

-- INV_MANAGER: read/write inventory and run reporting package
GRANT SELECT, INSERT, UPDATE ON wms.inventory      TO inv_manager;
GRANT SELECT, INSERT         ON wms.stock_dispatch TO inv_manager;
GRANT SELECT, INSERT         ON wms.stock_transfer TO inv_manager;
GRANT SELECT                 ON wms.v_warehouse_inventory_summary TO inv_manager;
GRANT EXECUTE                ON wms.pkg_reports    TO inv_manager;

-- WH_EMPLOYEE: read-only access to summary view
GRANT CREATE SESSION TO wh_employee;
GRANT SELECT ON wms.v_products_per_warehouse TO wh_employee;

-- Demo users
CREATE USER u_wh_admin  IDENTIFIED BY "Admin#123";
CREATE USER u_inv_mgr   IDENTIFIED BY "Mgr#123";
CREATE USER u_wh_emp    IDENTIFIED BY "Emp#123";

GRANT CREATE SESSION, wh_admin    TO u_wh_admin;
GRANT CREATE SESSION, inv_manager TO u_inv_mgr;
GRANT CREATE SESSION, wh_employee TO u_wh_emp;

PROMPT Security roles and demo users created successfully.
