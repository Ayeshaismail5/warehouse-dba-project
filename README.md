# Smart Warehouse and Supply Chain Management System (WMS)

A complete **Oracle 21c XE Database Administration Project** with an interactive **Streamlit Web Dashboard**, developed for the **Database Administration Lab — Fall 2026, Bahria University Karachi**.

The project demonstrates practical database administration concepts through a centralized warehouse and supply chain management system, including inventory operations, procurement, reporting, security, distributed database architecture, backup and recovery, and automated testing.

---

## 1. Tech Stack

| Category | Technologies |
|---|---|
| Database | Oracle 21c XE |
| Database Administration | SQL*Plus, PL/SQL |
| Frontend / UI | Python, Streamlit |
| Database Connectivity | `oracledb` |
| Data Processing | Pandas |
| Data Visualization | Plotly |

### Database Concepts Implemented

- Relational Database Schema
- PL/SQL Packages and Procedures
- Database Triggers
- Views and Materialized Views
- Quarterly Table Partitioning
- Distributed Database Architecture
- Horizontal Fragmentation and Replication
- Database Roles and Privileges
- Backup and Recovery
- Automated Database Testing

---

## 2. Project Structure

The project is organized into the following folders:

| Folder | Description | Owner |
|---|---|---|
| `00_setup/` | Initial WMS user creation and database privileges | Ayesha_Ismail |
| `01_master_data/` | Warehouses, products, suppliers, purchase orders, and query showcase | Ayesha_Ismail |
| `02_inventory_ops/` | Inventory and stock transaction management | Ayesha Tahir |
| `03_reporting_admin/` | Views, materialized views, and quarterly partitioning | Tooba Subhan |
| `04_packages/` | PL/SQL packages: `pkg_procurement`, `pkg_inventory`, and `pkg_reports` | All |
| `05_triggers/` | Business rule validations and low-stock alert triggers | All |
| `06_data/` | Sample datasets, including `inventory_data.sql` and `history_data.sql` | All |
| `07_security_backup/` | Database roles, privileges, and backup/recovery scripts | Tooba Subhan |
| `08_distribution/` | Distributed schemas, fragmentation, and replication (KHI/LHE/ISB) | Ayesha_Ismail |
| `ui/` | Streamlit web dashboard and Oracle database connection (`ui/db.py`) | All |
| `.streamlit/` | Streamlit configuration | All |
| `tests/` | Automated tests, including `run_all.sql` and `check_ui_objects.sql` | All |
| `docs/` | Project documentation and viva preparation guide (`PROJECT_GUIDE.md`) | All |

---

## 3. Installation and Setup

Follow these instructions to install and configure the database.

### Prerequisites

Make sure the following software is installed:

- Oracle Database 21c XE
- Oracle SQL*Plus
- Python 3.x
- Required Python packages (listed in `ui/requirements.txt`)

### Step 1: Create the WMS User

Connect to Oracle as `SYSTEM` and execute the following script **once**:

```sql
@00_setup/create_user.sql
```

This script creates the WMS database user and grants the required privileges.

### Step 2: Build the Database

Connect to Oracle using the newly created `WMS` account and execute:

```sql
@install.sql
```

This script installs the database objects and prepares the project environment.

---

## 4. Running Database Tests

After installing the database, execute the automated test scripts using the `WMS` account.

### Run All Tests

```sql
@tests/run_all.sql
```

### Check UI Database Objects

```sql
@tests/check_ui_objects.sql
```

### Run Individual Tests

You can also execute individual test scripts:

```sql
@tests/test_master_data.sql
@tests/test_reporting.sql
@tests/test_inventory.sql
@tests/test_procurement.sql
```

These scripts help verify the functionality of the database modules.

---

## 5. Query Showcase

To explore the master data queries and demonstrate database operations, execute:

```sql
@01_master_data/queries.sql
```

---

## 6. Distributed Database Setup

The project demonstrates distributed database concepts using three locations:

- KHI — Karachi
- LHE — Lahore
- ISB — Islamabad

**Important:** Inventory records must exist before running the distribution scripts.

### Step 1: Create Distribution Sites

Connect as `SYSTEM` and execute:

```sql
@08_distribution/01_create_sites.sql
```

### Step 2: Apply Fragmentation

Connect as `WMS` and execute:

```sql
@08_distribution/02_fragmentation.sql
```

### Step 3: Configure Replication

Continue as `WMS` and execute:

```sql
@08_distribution/03_replication.sql
```

---

## 7. Running the Streamlit Web Dashboard

The project includes an interactive Streamlit dashboard connected to the Oracle database.

### Step 1: Verify Oracle Connection

Make sure Oracle Database 21c XE is running.

Check the database connection settings in:

```text
ui/db.py
```

Ensure that the credentials match your local Oracle setup.

Default project credentials:

- **Username:** `wms`
- **Password:** `wms123`

### Step 2: Install Python Dependencies

Open the terminal from the project root directory and execute:

```bash
pip install -r ui/requirements.txt
```

This installs the required Python libraries.

### Step 3: Start the Streamlit Application

Run the following command:

```bash
python -m streamlit run ui/app.py
```

**Note:** Using `python -m streamlit` instead of `streamlit` helps avoid PATH-related issues on Windows.

### Step 4: Open the Dashboard

Once the application starts, your browser should automatically open the dashboard.

You can also access it manually through:

**http://localhost:8501**

Make sure the Oracle database is running and the connection credentials are correct before accessing the dashboard.

---

## 8. Rebuilding the Database From Scratch

To completely remove the existing project database objects and reinstall the system, execute the following scripts in order.

### Step 1: Uninstall Existing Objects

```sql
@uninstall.sql
```

### Step 2: Install Again

```sql
@install.sql
```

**Warning:** The uninstall script may remove existing project objects and data. Use it carefully, especially if you have records you want to preserve.

---

## 9. Project Highlights

The Smart Warehouse and Supply Chain Management System demonstrates the practical implementation of the following database administration features:

- **Centralized Warehouse Management:** Organizes warehouse, product, supplier, and purchase order information.
- **Inventory Management:** Handles stock records and inventory transactions.
- **Procurement Management:** Implements purchasing operations through PL/SQL packages.
- **Automated Business Rules:** Uses database triggers to enforce validations and generate low-stock alerts.
- **Advanced Reporting:** Uses views and materialized views for reporting and analysis.
- **Database Partitioning:** Implements quarterly partitioning for organized data management.
- **Distributed Database Management:** Demonstrates fragmentation and replication across Karachi, Lahore, and Islamabad.
- **Database Security:** Implements roles and privileges to control database access.
- **Backup and Recovery:** Includes database administration scripts.
- **Automated Testing:** Provides SQL test scripts to validate database functionality.
- **Interactive Dashboard:** Provides a Streamlit-based interface connected to Oracle Database.

---

## 10. Project Information

| Detail | Information |
|---|---|
| Project Name | Smart Warehouse and Supply Chain Management System (WMS) |
| Course | Database Administration Lab |
| Semester | Fall 2026 |
| University | Bahria University Karachi |
| Database | Oracle 21c XE |
| Frontend | Python and Streamlit |
| Project Type | Database Administration and Management System |
| Contributors | Ayesha_Ismail, Ayesha Tahir, Tooba Subhan |

---

**Smart Warehouse and Supply Chain Management System (WMS)**

*Developed as a Database Administration Lab project to demonstrate practical Oracle database administration, automation, security, distributed database management, and interactive reporting.*
