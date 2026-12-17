import pandas as pd
import plotly.express as px
import streamlit as st

from db import call_procedure, fetch_df

st.set_page_config(page_title="Smart WMS", page_icon="📦", layout="wide")

st.markdown("""
<style>
    @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');
    html, body, [class*="css"] { font-family: 'Inter', sans-serif; }
    .stApp { background-color: #0B1120; }
    section[data-testid="stSidebar"] { background-color: #0F172A; border-right: 1px solid #1E293B; }
    .kpi-card { background:#111827; border:1px solid #1F2937; border-radius:12px; padding:20px 22px;
                box-shadow:0 4px 12px rgba(0,0,0,.25); }
    .kpi-label { color:#94A3B8; font-size:.80rem; font-weight:500; text-transform:uppercase;
                 letter-spacing:.05em; margin-bottom:6px; }
    .kpi-value { color:#F8FAFC; font-size:1.75rem; font-weight:700; line-height:1.2; }
    .kpi-sub { color:#10B981; font-size:.78rem; margin-top:6px; font-weight:500; }
    .status-badge { display:inline-flex; align-items:center; gap:8px; background:rgba(16,185,129,.12);
                    border:1px solid rgba(16,185,129,.35); color:#34D399; padding:6px 12px;
                    border-radius:999px; font-size:.75rem; font-weight:600; margin-top:10px; }
    .status-dot { width:8px; height:8px; background-color:#10B981; border-radius:50%; }
    .page-title { font-size:1.85rem; font-weight:700; color:#F8FAFC; margin-bottom:2px; }
    .page-sub { color:#94A3B8; font-size:.92rem; margin-bottom:22px; }
</style>
""", unsafe_allow_html=True)


# ---------------------------------------------------------------- helpers
def style_chart(fig, title=""):
    fig.update_layout(
        title=dict(text=title, font=dict(color="#F8FAFC", size=15)),
        paper_bgcolor="#111827", plot_bgcolor="#111827",
        font=dict(color="#CBD5E1", family="Inter"),
        margin=dict(l=20, r=20, t=48, b=20),
        xaxis=dict(showgrid=False, linecolor="#1F2937"),
        yaxis=dict(gridcolor="#1F2937", zerolinecolor="#1F2937"),
        showlegend=False,
    )
    return fig


def safe_fetch(sql, what, params=None):
    """Load data; on failure show a readable message instead of crashing the page."""
    try:
        return fetch_df(sql, params)
    except Exception as e:  # noqa: BLE001
        st.error(f"Could not load {what}. Make sure install.sql ran without errors.\n\nDetails: {e}")
        return pd.DataFrame()


def has_cols(df, what, *cols):
    """True if df has the columns we need; otherwise explain what is different."""
    if not len(df.columns):
        return False
    missing = [c for c in cols if c not in df.columns]
    if missing:
        st.warning(f"{what}: expected columns {missing} but found {list(df.columns)}. "
                   f"Adjust the column names in ui/app.py to match your view.")
        return False
    return True


def kpi(col, label, value, sub):
    col.markdown(
        f'<div class="kpi-card"><div class="kpi-label">{label}</div>'
        f'<div class="kpi-value">{value}</div><div class="kpi-sub">{sub}</div></div>',
        unsafe_allow_html=True)


def title(text, sub):
    st.markdown(f'<div class="page-title">{text}</div>', unsafe_allow_html=True)
    st.markdown(f'<div class="page-sub">{sub}</div>', unsafe_allow_html=True)


def run_proc(name, params, ok_msg):
    """Call a PL/SQL procedure and show the result (database errors are shown as-is)."""
    try:
        call_procedure(name, params)
        st.success(ok_msg)
    except Exception as e:  # noqa: BLE001
        st.error(f"Database rejected the operation: {e}")


# ---------------------------------------------------------------- sidebar
with st.sidebar:
    st.markdown("### 📦 Smart WMS")
    st.caption("Warehouse & Supply Chain DBMS")
    st.markdown('<div class="status-badge"><span class="status-dot"></span>Oracle 21c XE • Connected</div>',
                unsafe_allow_html=True)
    st.divider()
    page = st.radio("Workspace",
                    ["Overview", "Inventory", "Procurement", "Operations",
                     "Reports & Partitions", "Audit Log"],
                    label_visibility="collapsed")
    st.divider()
    st.caption("Built by Ayesha Ismail, Ayesha Tahir & Tooba Subhan")

# ---------------------------------------------------------------- 1. Overview
if page == "Overview":
    title("Warehouse Overview", "Real-time KPIs across Karachi, Lahore and Islamabad depots.")
    df_sum = safe_fetch("SELECT * FROM v_warehouse_inventory_summary ORDER BY warehouse_id",
                        "v_warehouse_inventory_summary")
    df_io = safe_fetch("SELECT * FROM v_incoming_vs_outgoing ORDER BY warehouse_id",
                       "v_incoming_vs_outgoing")

    if has_cols(df_sum, "Warehouse summary view", "WAREHOUSE_NAME", "TOTAL_QUANTITY", "TOTAL_STOCK_VALUE"):
        total_units = int(df_sum["TOTAL_QUANTITY"].sum())
        total_val = float(df_sum["TOTAL_STOCK_VALUE"].sum())
        net_move = int(df_io["NET_MOVEMENT"].sum()) if has_cols(df_io, "Incoming vs outgoing view", "NET_MOVEMENT") else 0

        c1, c2, c3, c4 = st.columns(4)
        kpi(c1, "Active Warehouses", len(df_sum), "All hubs online")
        kpi(c2, "Total Units in Stock", f"{total_units:,}", "Across all SKUs")
        kpi(c3, "Inventory Value", f"PKR {total_val / 1_000_000:.2f}M", "Live valuation")
        kpi(c4, "Net Stock Movement", f"{net_move:+,}", "Incoming vs outgoing")

        st.write("")
        col1, col2 = st.columns(2)
        with col1:
            fig1 = px.bar(df_sum, x="WAREHOUSE_NAME", y="TOTAL_QUANTITY", color_discrete_sequence=["#6366F1"])
            fig1.update_traces(marker_line_width=0)
            st.plotly_chart(style_chart(fig1, "Units per Warehouse"))
        with col2:
            fig2 = px.bar(df_sum, x="WAREHOUSE_NAME", y="TOTAL_STOCK_VALUE", color_discrete_sequence=["#10B981"])
            fig2.update_traces(marker_line_width=0)
            st.plotly_chart(style_chart(fig2, "Stock Value per Warehouse (PKR)"))

        st.subheader("Warehouse Summary Table")
        st.dataframe(df_sum, hide_index=True)

# ---------------------------------------------------------------- 2. Inventory
elif page == "Inventory":
    title("Inventory Management", "Live stock levels; items below the product minimum are flagged LOW STOCK.")
    df_inv = safe_fetch("""
        SELECT w.warehouse_name, i.product_id, p.product_name, i.quantity, p.min_stock_level,
               CASE WHEN i.quantity < p.min_stock_level THEN 'LOW STOCK' ELSE 'HEALTHY' END AS status
        FROM inventory i
        JOIN product p   ON p.product_id   = i.product_id
        JOIN warehouse w ON w.warehouse_id = i.warehouse_id
        ORDER BY i.warehouse_id, i.product_id""", "inventory")
    if has_cols(df_inv, "Inventory query", "WAREHOUSE_NAME", "STATUS"):
        c1, c2, c3 = st.columns(3)
        kpi(c1, "Stock Rows", len(df_inv), "Product x warehouse")
        kpi(c2, "Low Stock Items", int((df_inv["STATUS"] == "LOW STOCK").sum()), "Below minimum level")
        kpi(c3, "Total Units", f"{int(df_inv['QUANTITY'].sum()):,}", "All warehouses")
        st.write("")
        wh = st.selectbox("Filter by Warehouse", ["All Warehouses"] + sorted(df_inv["WAREHOUSE_NAME"].unique()))
        only_low = st.checkbox("Show only low stock")
        if wh != "All Warehouses":
            df_inv = df_inv[df_inv["WAREHOUSE_NAME"] == wh]
        if only_low:
            df_inv = df_inv[df_inv["STATUS"] == "LOW STOCK"]
        st.dataframe(df_inv, hide_index=True)

# ---------------------------------------------------------------- 3. Procurement
elif page == "Procurement":
    title("Procurement & Purchase Orders", "Supplier orders, receiving warehouses, status and value.")
    df_po = safe_fetch("""
        SELECT po.po_id, s.supplier_name, w.warehouse_name, e.emp_name AS created_by,
               po.order_date, po.status,
               SUM(pd.quantity * pd.unit_cost)     AS order_value,
               SUM(pd.received_qty * pd.unit_cost) AS received_value
        FROM purchase_order po
        JOIN supplier s   ON s.supplier_id  = po.supplier_id
        JOIN warehouse w  ON w.warehouse_id = po.warehouse_id
        JOIN employee e   ON e.employee_id  = po.employee_id
        LEFT JOIN purchase_details pd ON pd.po_id = po.po_id
        GROUP BY po.po_id, s.supplier_name, w.warehouse_name, e.emp_name, po.order_date, po.status
        ORDER BY po.po_id""", "purchase orders")
    if has_cols(df_po, "Purchase order query", "STATUS"):
        c1, c2, c3 = st.columns(3)
        kpi(c1, "Purchase Orders", len(df_po), "All statuses")
        kpi(c2, "Open Orders", int(df_po["STATUS"].isin(["PENDING", "PARTIAL"]).sum()), "Pending or partial")
        kpi(c3, "Total Order Value", f"PKR {df_po['ORDER_VALUE'].sum() / 1_000_000:.2f}M", "Excl. cancelled lines")
        st.write("")
        st.dataframe(df_po, hide_index=True)

    st.subheader("Supplier-wise Purchase Report")
    df_sup = safe_fetch("SELECT * FROM v_supplier_purchase_report ORDER BY order_value DESC",
                        "v_supplier_purchase_report")
    if has_cols(df_sup, "Supplier report view", "SUPPLIER_NAME", "ORDER_VALUE"):
        fig = px.bar(df_sup, x="SUPPLIER_NAME", y="ORDER_VALUE", color_discrete_sequence=["#818CF8"])
        st.plotly_chart(style_chart(fig, "Order Value per Supplier (PKR)"))
        st.dataframe(df_sup, hide_index=True)

# ---------------------------------------------------------------- 4. Operations
elif page == "Operations":
    title("Stock Operations", "These forms call the PL/SQL packages. Business rules live in the database, not in this app.")
    tab_rec, tab_disp, tab_trf = st.tabs(["Receive Stock (PKG_PROCUREMENT)", "Dispatch (PKG_INVENTORY)",
                                          "Transfer (PKG_INVENTORY)"])
    emps = safe_fetch("SELECT employee_id, emp_name FROM employee ORDER BY employee_id", "employees")
    whs = safe_fetch("SELECT warehouse_id, warehouse_name FROM warehouse ORDER BY warehouse_id", "warehouses")
    prods = safe_fetch("SELECT product_id, product_name FROM product ORDER BY product_id", "products")

    if len(emps) and len(whs) and len(prods):
        emp_map = {f"{r.EMP_NAME} ({r.EMPLOYEE_ID})": int(r.EMPLOYEE_ID) for r in emps.itertuples()}
        wh_map = {f"{r.WAREHOUSE_NAME}": int(r.WAREHOUSE_ID) for r in whs.itertuples()}
        pr_map = {f"{r.PRODUCT_NAME} ({r.PRODUCT_ID})": int(r.PRODUCT_ID) for r in prods.itertuples()}

        with tab_rec:
            open_po = safe_fetch("SELECT po_id, status FROM purchase_order WHERE status IN ('PENDING','PARTIAL') ORDER BY po_id",
                                 "open purchase orders")
            if len(open_po):
                po_id = int(st.selectbox("Purchase order", list(open_po["PO_ID"])))
                lines = safe_fetch("""SELECT p.product_id, p.product_name, pd.quantity - pd.received_qty AS outstanding
                                      FROM purchase_details pd JOIN product p ON p.product_id = pd.product_id
                                      WHERE pd.po_id = :po AND pd.received_qty < pd.quantity ORDER BY p.product_id""",
                                   "PO lines", {"po": po_id})
                if len(lines):
                    st.dataframe(lines, hide_index=True)
                    line_map = {f"{r.PRODUCT_NAME} ({r.PRODUCT_ID}) - outstanding {r.OUTSTANDING}": int(r.PRODUCT_ID)
                                for r in lines.itertuples()}
                    pick = st.selectbox("Product", list(line_map))
                    qty = st.number_input("Quantity received", min_value=0, value=1, step=1, key="rec_qty")
                    if st.button("Receive stock", type="primary"):
                        run_proc("pkg_procurement.receive_stock", [po_id, line_map[pick], int(qty)],
                                 "Stock received. Inventory, PO status and STOCK_TRANSACTION were updated.")
                else:
                    st.info("Nothing outstanding on this purchase order.")
            else:
                st.info("No open purchase orders.")

        with tab_disp:
            w = st.selectbox("Warehouse", list(wh_map), key="d_wh")
            p = st.selectbox("Product", list(pr_map), key="d_pr")
            q = st.number_input("Quantity", min_value=0, value=1, step=1, key="d_q")
            by = st.selectbox("Dispatched by", list(emp_map), key="d_by")
            dest = st.text_input("Destination", value="Retail Store")
            st.caption("Try a quantity larger than the stock: the package rejects it (ORA-20101).")
            if st.button("Dispatch stock", type="primary"):
                run_proc("pkg_inventory.dispatch_stock", [pr_map[p], wh_map[w], int(q), emp_map[by], dest],
                         "Stock dispatched.")

        with tab_trf:
            fw = st.selectbox("From warehouse", list(wh_map), key="t_from")
            tw = st.selectbox("To warehouse", list(wh_map), index=1, key="t_to")
            tp = st.selectbox("Product", list(pr_map), key="t_pr")
            tq = st.number_input("Quantity", min_value=0, value=1, step=1, key="t_q")
            tby = st.selectbox("Transferred by", list(emp_map), key="t_by")
            st.caption("Same source and destination is rejected (ORA-20102). The transfer is all-or-nothing.")
            if st.button("Transfer stock", type="primary"):
                run_proc("pkg_inventory.transfer_stock", [pr_map[tp], wh_map[fw], wh_map[tw], int(tq), emp_map[tby]],
                         "Stock transferred.")

# ---------------------------------------------------------------- 5. Reports
elif page == "Reports & Partitions":
    title("Reports, Materialized Views & Partitions", "Powered by PKG_REPORTS and the partitioned STOCK_TRANSACTION table.")
    if st.button("↻ Refresh Materialized Views", type="primary"):
        run_proc("pkg_reports.refresh_all_mviews", [], "Materialized views refreshed via PKG_REPORTS.")

    col1, col2 = st.columns(2)
    with col1:
        df_md = safe_fetch("SELECT * FROM mv_most_dispatched ORDER BY total_dispatched_qty DESC",
                           "mv_most_dispatched")
        if has_cols(df_md, "Most dispatched view", "PRODUCT_NAME", "TOTAL_DISPATCHED_QTY"):
            fig_md = px.bar(df_md, x="PRODUCT_NAME", y="TOTAL_DISPATCHED_QTY", color_discrete_sequence=["#818CF8"])
            st.plotly_chart(style_chart(fig_md, "Most Dispatched Products (Materialized View)"))
    with col2:
        df_q = safe_fetch("""SELECT TO_CHAR(txn_date, 'YYYY"-Q"Q') AS quarter, COUNT(*) AS row_cnt
                             FROM stock_transaction GROUP BY TO_CHAR(txn_date, 'YYYY"-Q"Q') ORDER BY 1""",
                          "stock transactions by quarter")
        if has_cols(df_q, "Quarter query", "QUARTER", "ROW_CNT"):
            fig_p = px.bar(df_q, x="QUARTER", y="ROW_CNT", color_discrete_sequence=["#10B981"])
            st.plotly_chart(style_chart(fig_p, "STOCK_TRANSACTION rows per quarter"))

    st.subheader("Partitions of STOCK_TRANSACTION")
    df_parts = safe_fetch("""SELECT partition_name, high_value, partition_position
                             FROM user_tab_partitions WHERE table_name = 'STOCK_TRANSACTION'
                             ORDER BY partition_position""", "partition list")
    st.dataframe(df_parts, hide_index=True)

    st.subheader("Incoming vs Outgoing Movement")
    st.dataframe(safe_fetch("SELECT * FROM v_incoming_vs_outgoing ORDER BY warehouse_id",
                            "v_incoming_vs_outgoing"), hide_index=True)

# ---------------------------------------------------------------- 6. Audit log
elif page == "Audit Log":
    title("System Audit Log", "Trigger-based history of INSERT, UPDATE and DELETE on PRODUCT and INVENTORY.")
    df_audit = safe_fetch("SELECT * FROM audit_log ORDER BY audit_id DESC FETCH FIRST 500 ROWS ONLY", "audit log")
    if len(df_audit.columns):
        c1, c2 = st.columns(2)
        kpi(c1, "Audit Rows Shown", len(df_audit), "Latest 500")
        if "TABLE_NAME" in df_audit.columns:
            kpi(c2, "Tables Audited", df_audit["TABLE_NAME"].nunique(), "PRODUCT, INVENTORY")
        st.write("")
        st.dataframe(df_audit, hide_index=True)
