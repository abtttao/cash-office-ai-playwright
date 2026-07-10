"""
db_helper.py — read-only PostgreSQL query helper for Cash Office Rebuild test-data-scout.

Usage:
    from scripts.db_helper import run_query
    rows = run_query("SELECT id, status FROM cash_sessions WHERE branch_id = %s", (branch_id,))

Connection details are loaded from the .env file. This module enforces read-only access
by raising an error if a non-SELECT statement is attempted.
"""
import os
import re

import psycopg2
import psycopg2.extras
from dotenv import load_dotenv

load_dotenv()

_WRITE_PATTERN = re.compile(
    r"^\s*(INSERT|UPDATE|DELETE|DROP|CREATE|ALTER|TRUNCATE|GRANT|REVOKE)",
    re.IGNORECASE,
)


def _get_connection():
    return psycopg2.connect(
        host=os.environ["CASH_DB_HOST"],
        port=int(os.environ.get("CASH_DB_PORT", 5432)),
        dbname=os.environ["CASH_DB_NAME"],
        user=os.environ["CASH_DB_USER"],
        password=os.environ["CASH_DB_PASS"],
    )


def run_query(sql: str, params: tuple = ()) -> list[dict]:
    """Execute a read-only SELECT query and return rows as a list of dicts."""
    if _WRITE_PATTERN.match(sql):
        raise ValueError(
            "db_helper is read-only. Write queries are not permitted in test automation. "
            "File a handoff with type 'data' if test data needs to be created."
        )
    conn = _get_connection()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute(sql, params)
            return [dict(row) for row in cur.fetchall()]
    finally:
        conn.close()


def find_internal_user(email: str = None, role_id: int = None, active_only: bool = True) -> list[dict]:
    """Find app users from internal_users (116 rows). 'users' table is empty — use this."""
    clauses, params = [], []
    if email:
        clauses.append("email = %s")
        params.append(email)
    if role_id:
        clauses.append("role_id = %s")
        params.append(role_id)
    if active_only:
        clauses.append("status = TRUE")
    where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
    return run_query(
        f"SELECT id, staff_id, email, user_name, rolecode, role_id, buname, bu_id, status "
        f"FROM internal_users {where} ORDER BY id",
        tuple(params),
    )


def find_ap_invoice(invoicestatus: str = None, bu_id: int = None, limit: int = 10) -> list[dict]:
    """Find Paid Out (AP) invoices from accountspayables (2,162 rows)."""
    clauses, params = [], []
    if invoicestatus:
        clauses.append("invoicestatus = %s")
        params.append(invoicestatus)
    if bu_id:
        clauses.append("bu_id = %s")
        params.append(bu_id)
    where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
    return run_query(
        f"SELECT id, invoicenumber, invoicedate, businessunit, bu_id, supplier, "
        f"invoicestatus, approval_status, totalinvoiceamount, created_at "
        f"FROM accountspayables {where} ORDER BY created_at DESC LIMIT {limit}",
        tuple(params),
    )


def find_ar_receipt(status: str = None, bu_id: int = None, limit: int = 10) -> list[dict]:
    """Find Paid In receipts from accounts_receipts (4,331 rows)."""
    clauses, params = [], []
    if status:
        clauses.append("status = %s")
        params.append(status)
    where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
    return run_query(
        f"SELECT id, receiptnumber, receiptdate, businessunit, receipttype, "
        f"enteredamount, status, created_at "
        f"FROM accounts_receipts {where} ORDER BY created_at DESC LIMIT {limit}",
        tuple(params),
    )


def find_ar_received(status: str = None, limit: int = 10) -> list[dict]:
    """Find Paid In received invoices from accounts_receiveds (4,593 rows)."""
    clauses, params = [], []
    if status:
        clauses.append("status = %s")
        params.append(status)
    where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
    return run_query(
        f"SELECT id, invoicenumber, invoicedate, businessunit, invoicetype, "
        f"invoicetotal, status, created_at "
        f"FROM accounts_receiveds {where} ORDER BY created_at DESC LIMIT {limit}",
        tuple(params),
    )


def find_approval_limits(bu_id: int = None, role_id: int = None) -> list[dict]:
    """Find approval limit config (80 rows — amount thresholds per role and BU)."""
    clauses, params = [], []
    if bu_id:
        clauses.append("bu_id = %s")
        params.append(bu_id)
    if role_id:
        clauses.append("role_id = %s")
        params.append(role_id)
    where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
    return run_query(
        f"SELECT id, buname, bu_id, rolename, role_id, approvalformname, "
        f"approvedamountmin, approvedamount, status "
        f"FROM approvallimits {where} ORDER BY bu_id, role_id",
        tuple(params),
    )


def list_roles() -> list[dict]:
    """Return all role definitions (15 rows)."""
    return run_query("SELECT id, name, typeemployee FROM roles WHERE deleted_at IS NULL ORDER BY id")
