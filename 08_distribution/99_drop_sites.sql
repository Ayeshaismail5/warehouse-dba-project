-- Run as SYSTEM to remove the three site schemas:  @08_distribution/99_drop_sites.sql
ALTER SESSION SET CONTAINER = XEPDB1;
WHENEVER SQLERROR CONTINUE
DROP USER wms_khi CASCADE;
DROP USER wms_lhe CASCADE;
DROP USER wms_isb CASCADE;
