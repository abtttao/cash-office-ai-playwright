"""
export_excel.py — generate an Excel TC tracker from Robot Framework suite files.

Scans tests/suites/**/*.robot, extracts test case names and [Tags],
then writes reports/tc_tracker_<date>.xlsx.

Columns: TC ID | Feature | Suite File | Test Case Name | Tags | Automated | Jira Ref

Usage:
    python scripts/export_excel.py
    python scripts/export_excel.py --output reports/my_tracker.xlsx
"""
import argparse
import re
import sys
from datetime import date
from pathlib import Path

import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment

SUITE_ROOT = Path("tests/suites")
JIRA_TAG_PATTERN = re.compile(r"FINP2P-\d+", re.IGNORECASE)


def parse_suite(path: Path) -> list[dict]:
    records = []
    feature = path.parent.name
    in_testcases = False
    current_tc = None
    current_tags: list[str] = []

    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if stripped == "*** Test Cases ***":
            in_testcases = True
            continue
        if stripped.startswith("***") and stripped != "*** Test Cases ***":
            if in_testcases and current_tc:
                records.append({"feature": feature, "suite": path.name, "name": current_tc, "tags": current_tags})
            in_testcases = False
            current_tc = None
            current_tags = []
            continue
        if not in_testcases:
            continue
        if line and not line.startswith(" ") and not line.startswith("\t") and stripped and not stripped.startswith("#"):
            if current_tc:
                records.append({"feature": feature, "suite": path.name, "name": current_tc, "tags": current_tags})
            current_tc = stripped
            current_tags = []
        elif stripped.lower().startswith("[tags]"):
            tag_line = stripped[len("[tags]"):].strip()
            current_tags = [t.strip() for t in tag_line.split() if t.strip()]

    if in_testcases and current_tc:
        records.append({"feature": feature, "suite": path.name, "name": current_tc, "tags": current_tags})

    return records


def write_excel(records: list[dict], output_path: Path) -> None:
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "TC Tracker"

    header_font = Font(bold=True, color="FFFFFF")
    header_fill = PatternFill(fill_type="solid", fgColor="1F4E79")
    center = Alignment(horizontal="center", vertical="center", wrap_text=True)

    headers = ["TC ID", "Feature", "Suite File", "Test Case Name", "Tags", "Automated", "Jira Ref"]
    col_widths = [8, 20, 30, 50, 30, 12, 14]

    for col, (header, width) in enumerate(zip(headers, col_widths), 1):
        cell = ws.cell(row=1, column=col, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = center
        ws.column_dimensions[cell.column_letter].width = width

    ws.row_dimensions[1].height = 25

    feature_counter: dict[str, int] = {}
    for row_idx, rec in enumerate(records, 2):
        feat = rec["feature"].upper().replace("_", "")
        feature_counter[feat] = feature_counter.get(feat, 0) + 1
        tc_id = f"{feat}-{feature_counter[feat]:03d}"
        tags_str = "  ".join(rec["tags"])
        jira_refs = "  ".join(JIRA_TAG_PATTERN.findall(tags_str)) or "N/A"

        values = [tc_id, rec["feature"], rec["suite"], rec["name"], tags_str, "Y", jira_refs]
        for col, val in enumerate(values, 1):
            cell = ws.cell(row=row_idx, column=col, value=val)
            cell.alignment = Alignment(vertical="center", wrap_text=True)

    ws.freeze_panes = "A2"
    output_path.parent.mkdir(parents=True, exist_ok=True)
    wb.save(output_path)
    print(f"Wrote {len(records)} test case(s) to {output_path}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", default=f"reports/tc_tracker_{date.today().isoformat()}.xlsx")
    args = parser.parse_args()

    suites = list(SUITE_ROOT.glob("**/*.robot"))
    if not suites:
        print(f"No .robot files found under {SUITE_ROOT}")
        sys.exit(1)

    all_records: list[dict] = []
    for suite in sorted(suites):
        all_records.extend(parse_suite(suite))

    write_excel(all_records, Path(args.output))


if __name__ == "__main__":
    main()
