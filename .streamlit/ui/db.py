"""Database helper for the Streamlit UI (python-oracledb thin mode: no Oracle client needed)."""
import oracledb
import pandas as pd

DB_USER = "wms"
DB_PASSWORD = "wms123"
DB_DSN = "localhost:1521/XEPDB1"


def get_connection():
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)


def fetch_df(query, params=None):
    """Run a SELECT and return a DataFrame (column names come back UPPERCASE)."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query, params or {})
            cols = [c[0] for c in cur.description]
            return pd.DataFrame(cur.fetchall(), columns=cols)


def call_procedure(proc_name, params=None):
    """Call a stored procedure, e.g. call_procedure('pkg_inventory.dispatch_stock', [101, 1, 5, 1002, 'Shop'])."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.callproc(proc_name, params or [])
        conn.commit()
