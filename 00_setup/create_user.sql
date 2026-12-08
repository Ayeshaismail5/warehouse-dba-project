-- =====================================================================
-- 00_setup/create_user.sql
-- Run ONCE per computer, connected as SYSTEM (not as WMS):
--   sqlplus system/<your_password>@localhost:1521/XEPDB1
--   SQL> @00_setup/create_user.sql
-- Creates the project schema WMS in the pluggable database XEPDB1.
-- =====================================================================
SET ECHO ON
WHENEVER SQLERROR CONTINUE

ALTER SESSION SET CONTAINER = XEPDB1;

CREATE USER wms IDENTIFIED BY wms123
  DEFAULT TABLESPACE users
  TEMPORARY TABLESPACE temp
  QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM,
      CREATE MATERIALIZED VIEW, CREATE DATABASE LINK, CREATE JOB TO wms;

PROMPT WMS user created. Connect with: sqlplus wms/wms123@localhost:1521/XEPDB1
