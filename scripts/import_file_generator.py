"""
Robot Framework library — generates Remaining Balance import Excel files at runtime.

Load in any .robot file:
    Library    ${CURDIR}${/}..${/}..${/}..${/}scripts${/}import_file_generator.py

Keywords:

    Create Remaining Balance Import File
        output_path, supplier_site, store_number, cost_center, store_type,
        date_offset_days, fixed_float
        → 1 data row, date written as Excel datetime value.

    Create Remaining Balance Import File Wrong Date
        output_path, supplier_site, store_number, cost_center, store_type,
        date_string, fixed_float
        → 1 data row, date written as plain TEXT (for wrong-format/invalid-date tests).

    Create Multi Row Import File
        output_path, *row_specs
        → N data rows. Each row_spec is a comma-separated string:
          "SUPPLIER_SITE,STORE_NUMBER,COST_CENTER,STORE_TYPE,DATE_TYPE,DATE_VALUE,FIXED_FLOAT"
          DATE_TYPE "offset": DATE_VALUE is integer days from today → Excel datetime
          DATE_TYPE "text":   DATE_VALUE is written as plain text (invalid date tests)
        → Returns output_path.

    Create Empty Import File
        output_path
        → Template sheet with header only, 0 data rows (edge-case test).
"""
import openpyxl
from datetime import datetime, timedelta
import os


def create_remaining_balance_import_file(
    output_path,
    supplier_site,
    store_number,
    cost_center,
    store_type,
    date_offset_days,
    fixed_float,
):
    """Generate a Remaining Balance import file (Template sheet) with the given field values."""
    _base = os.path.join(
        os.path.dirname(__file__),
        "..", "tests", "resources", "test_files", "valid_import_data.xlsx",
    )
    wb = openpyxl.load_workbook(os.path.normpath(_base))
    ws = wb["Template"]

    effective_date = datetime.now() + timedelta(days=int(date_offset_days))

    ws["A2"] = str(supplier_site)
    ws["B2"] = str(store_number)
    ws["C2"] = str(cost_center)
    ws["D2"] = str(store_type)
    ws["E2"] = effective_date          # stored as Excel date value
    ws["F2"] = float(str(fixed_float))

    out = os.path.normpath(output_path)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    wb.save(out)
    return out


def create_remaining_balance_import_file_wrong_date(
    output_path,
    supplier_site,
    store_number,
    cost_center,
    store_type,
    date_string,
    fixed_float,
):
    """Same as create_remaining_balance_import_file but writes date_string as plain TEXT.
    Use to test wrong date format rejection — cell E2 gets a string like '2026-07-23'
    instead of a proper Excel datetime value."""
    _base = os.path.join(
        os.path.dirname(__file__),
        "..", "tests", "resources", "test_files", "valid_import_data.xlsx",
    )
    wb = openpyxl.load_workbook(os.path.normpath(_base))
    ws = wb["Template"]

    ws["A2"] = str(supplier_site)
    ws["B2"] = str(store_number)
    ws["C2"] = str(cost_center)
    ws["D2"] = str(store_type)
    ws["E2"] = str(date_string)          # stored as TEXT, not Excel datetime
    ws["F2"] = float(str(fixed_float))

    out = os.path.normpath(output_path)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    wb.save(out)
    return out


_BASE_TEMPLATE = os.path.join(
    os.path.dirname(__file__),
    "..", "tests", "resources", "test_files", "valid_import_data.xlsx",
)


def _load_template():
    wb = openpyxl.load_workbook(os.path.normpath(_BASE_TEMPLATE))
    return wb, wb["Template"]


def _save(wb, output_path):
    out = os.path.normpath(output_path)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    wb.save(out)
    return out


def create_multi_row_import_file(output_path, *row_specs):
    """Generate a multi-row Remaining Balance import file.

    Each row_spec is a comma-separated string:
        "SUPPLIER_SITE,STORE_NUMBER,COST_CENTER,STORE_TYPE,DATE_TYPE,DATE_VALUE,FIXED_FLOAT"

    DATE_TYPE options:
        "offset" — DATE_VALUE is an integer (days from today); stored as Excel datetime.
        "text"   — DATE_VALUE is written as a plain text string (invalid-date tests).
    """
    wb, ws = _load_template()
    for row in ws.iter_rows(min_row=2, max_row=ws.max_row):
        for cell in row:
            cell.value = None

    for i, spec in enumerate(row_specs):
        parts = [p.strip() for p in str(spec).split(",", 6)]
        if len(parts) != 7:
            raise ValueError(
                f"row_spec must have 7 comma-separated fields, got {len(parts)}: {spec!r}"
            )
        supplier_site, store_number, cost_center, store_type, date_type, date_value, fixed_float = parts
        excel_row = 2 + i
        ws.cell(excel_row, 1, str(supplier_site))
        ws.cell(excel_row, 2, str(store_number))
        ws.cell(excel_row, 3, str(cost_center))
        ws.cell(excel_row, 4, str(store_type))
        if date_type.lower() == "offset":
            date_obj = datetime.now() + timedelta(days=int(date_value))
            ws.cell(excel_row, 5, date_obj)
        else:
            ws.cell(excel_row, 5, str(date_value))
        ws.cell(excel_row, 6, float(str(fixed_float)))

    return _save(wb, output_path)


def create_empty_import_file(output_path):
    """Generate an import file with the Template header row only (0 data rows).
    Edge-case test: import an empty file — app should not crash."""
    wb, ws = _load_template()
    for row in ws.iter_rows(min_row=2, max_row=ws.max_row):
        for cell in row:
            cell.value = None
    return _save(wb, output_path)
