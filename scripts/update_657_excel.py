# update_657_excel.py — patch TC_FINP2P657_Import_Error_Log.xlsx with not-active rule changes
import openpyxl

src = "Testcases/TC_FINP2P657_Import_Error_Log.xlsx"

wb = openpyxl.load_workbook(src)
ws = wb.active


def v(row, col, value):
    ws.cell(row=row, column=col).value = value


# ── Group F separator ─────────────────────────────────────────────────────────
v(40, 2, "─── Group F: Inactive / Not-Active & Duplicate Record ───")

# ── TC_657_006 (Excel row 11) ─────────────────────────────────────────────────
v(11, 3, 'Import 1 row: Supplier Site มี Inactive → "not active" error — popup structure')
v(11, 9, (
    'Popup: "Imported: 0 Failed: 1 row(s)"\n'
    '► Row 2: error contains "not active" / "not been activated"\n'
    '► Error entry = 1\n'
    '► ปุ่ม Download Log ปรากฏ'
))

# ── TC_657_021 (Excel row 29) — Row 6 ซ้ำ Supplier Site Inactive → not active ─
v(29, 5, (
    "Row 2: WFSP-LARDPRAO (Store=6619, CC=15241, SUPERMARKET) CC=99999 (mismatch)\n"
    "Row 3: WF-TRAD (Store=5093, CC=10143, HYPERMARKET) Date=เมื่อวาน (past)\n"
    "Row 4: WF-TRAD (Store=5093, CC=10143, HYPERMARKET) Date=วันนี้ (today)\n"
    "Row 5: WFSP-LARDPRAO (Store=6619, CC=15241, SUPERMARKET) Float=-500 (negative)\n"
    "Row 6: WF-PATTAYA (Store=5004, CC=10054, HYPERMARKET)\n"
    "       (Inactive pre-condition → not active)\n"
    "Row 7: WF-PATTAYA (Store=5004, CC=10054, HYPERMARKET) Date=30-Feb-26\n"
    "       (Inactive ยังอยู่ → not active + invalid date)"
))
v(29, 9, (
    "Log:\n"
    '► Row 2: "mismatch"\n'
    '► Row 3: "earlier than the current date"\n'
    '► Row 4: "current date"\n'
    '► Row 5: "negative"\n'
    '► Row 6: "not active" (Inactive Supplier Site)\n'
    '► Row 7: "not active" + invalid date error\n'
    "► ทุก entry มี EN + TH"
))

# ── TC_657_031 (Excel row 41) ─────────────────────────────────────────────────
v(41, 3, 'Inactive Supplier Site มีใน DB → "not active" error — import fail')
v(41, 9, (
    'Popup: "Imported: 0 Failed: 1 row(s)"\n'
    '► Row 2: "not active" error (ไม่ใช่ "duplicate")\n'
    '► record ใหม่ไม่ถูก insert'
))

# ── TC_657_032 (Excel row 42) ─────────────────────────────────────────────────
v(42, 3, 'Intra-file: Row 2 pass → Inactive, Row 3 same Supplier Site → "not active" error')
v(42, 9, (
    'Popup: "Imported: 1 Failed: 1 row(s)"\n'
    "► Row 2: import สำเร็จ → สร้าง Inactive record\n"
    '► Row 3: fail → "not active" error\n'
    "    (Inactive จาก Row 2 ถูกตรวจพบ — Inactive check ใช้ Supplier Site เท่านั้น)"
))

# ── TC_657_033 (Excel row 43) ─────────────────────────────────────────────────
v(43, 3, 'Intra-file: 3 rows WF-PATTAYA — Row 2 pass, Row 3+4 fail "not active"')
v(43, 9, (
    'Popup: "Imported: 1 Failed: 2 row(s)"\n'
    '► Body: Row 3 "not active" error\n'
    "Log:\n"
    '► Row 3: "not active"\n'
    '► Row 4: "not active"'
))

# ── TC_657_034 (Excel row 44) ─────────────────────────────────────────────────
v(44, 3, 'Inactive Supplier Site, Effective Date ต่างกัน → "not active" (Date ไม่ใช่ key)')
v(44, 9, (
    'Popup: "Imported: 0 Failed: 1 row(s)"\n'
    '► Row 2: "not active" error\n'
    "► ยืนยัน: Inactive check แค่ Supplier Site ไม่ใช่ Effective Date\n"
    "    (Date ต่างกันก็ยัง fail เพราะ Supplier Site เดิม)"
))

# ── TC_657_035 (Excel row 45) ─────────────────────────────────────────────────
v(45, 3, 'Inactive Supplier Site, Fixed Float ต่างกัน → "not active" (Float ไม่ใช่ key สำหรับ Inactive)')
v(45, 9, (
    'Popup: "Imported: 0 Failed: 1 row(s)"\n'
    '► Row 2: "not active" error\n'
    "► ยืนยัน: Inactive check แค่ Supplier Site ไม่สน Float\n"
    '    (ต่างจาก "duplicate" check ที่ต้องใช้ทั้ง Supplier Site + Fixed Float)'
))

# ── TC_657_036 (Excel row 46) ─────────────────────────────────────────────────
v(46, 3, 'Upload ไฟล์ซ้ำครั้งที่ 2 → ทุก row "not active" (records เป็น Inactive จาก upload ครั้ง 1)')
v(46, 9, (
    "Upload ครั้งที่ 2:\n"
    'Popup: "Imported: 0 Failed: 2 row(s)"\n'
    '► Body: Row 2 "not active" error\n'
    "Log:\n"
    '► Row 2: "not active"\n'
    '► Row 3: "not active"'
))

# ── TC_657_037 (Excel row 47) ─────────────────────────────────────────────────
v(47, 3, '"not active" + Negative Float → popup และ log แสดง 2 errors บน row เดียวกัน')
v(47, 9, (
    'Popup: "Imported: 0 Failed: 1 row(s)"\n'
    '► Row 2: "not active" error (Inactive Supplier Site)\n'
    '► Row 2: "negative" error (Fixed Float = -500)  (2 entries)\n'
    'Log: "not active" + "negative"\n'
    '(ไม่มี "duplicate" ใน log)'
))

wb.save(src)
print(f"Saved: {src}")
print("Updated rows: 11 (TC006), 29 (TC021), 40 (Group F), 41-47 (TC031-037)")
