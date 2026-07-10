## Pipeline Status: DONE

- Agent: test-runner
- Feature: F03 (Master Data - Remaining Balance)
- Jira: FINP2P-670
- Blocked on: None

---

## Run Summary

| Field | Value |
|---|---|
| Suite | tests/suites/master_data/remaining_balance_regression.robot |
| Output directory | C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-55 |
| Python | C:\Users\TH15010814\OneDrive - Lotus's\Documents\automation_setup3\Python\python.exe |
| Run date | 2026-06-24 |
| Timestamp | 2026-06-24_14-55 |
| Total tests | 14 |
| Passed | 14 |
| Failed | 0 |
| Skipped | 0 |
| Overall result | PASS |
| Exit code | 0 |

---

## Per-Test Results

| Test Name | Result | Key Log Line |
|---|---|---|
| TC_RB_VAL_001: Mismatched Master Data Is Rejected | PASS | Validation dialog text: Warning - The supplier site, store number, cost center, and store type mismatch master data in the database. |
| TC_RB_VAL_002: Past Effective Date Is Rejected | PASS | Testing with past date: 23-JUN-26 / Validation dialog: Supplier site WF-PATTAYA can't import / add the effective date earlier than the current date. |
| TC_RB_VAL_003: Today Effective Date Is Rejected | PASS | Testing with today's date: 24-JUN-26 / Validation dialog: Supplier site WF-PATTAYA is enabled to import / add the effective date to the current date. |
| TC_RB_VAL_004: Negative Fixed Float Is Rejected | PASS | Validation dialog text: Warning - Supplier site WF-PATTAYA can't import / add a fixed float that is a negative amount. |
| TC_RB_VAL_005: Import Wrong Template Is Rejected | PASS | Validation dialog text: Error - Enabled to import the master data, wrong template. |
| TC_RB_VAL_006: Wrong File Types Are Rejected | PASS | 8 file types tested (.txt .pdf .csv .docx .png .jpg .zip .xml) — all rejected with "wrong file type" dialog. |
| TC_RB_VAL_007: Duplicate Record Is Rejected | PASS | First record created / duplicate rejected: "The remaining balance is duplicated." / Deleted existing WF-PATTAYA record |
| TC_RB_IMP_001: Import Via Valid Template Creates Record | PASS | Post-import dialog: Imported successfully: 1 row(s) Failed: 0 row(s) / PASS: WF-PATTAYA row found after import / Deleted existing WF-PATTAYA record |
| TC_RB_IMP_VAL_001: Import Mismatched Master Data Is Rejected | PASS | Generated import_wrong_costcenter.xlsx / Failed: 1 row(s) — Row 2: supplier site, store number, cost center, and store type mismatch |
| TC_RB_IMP_VAL_002: Import Past Effective Date Is Rejected | PASS | Generated import_past_date.xlsx / Failed: 1 row(s) — Row 2: effective date earlier than the current date |
| TC_RB_IMP_VAL_003: Import Today Effective Date Is Rejected | PASS | Generated import_today_date.xlsx / Failed: 1 row(s) — Row 2: effective date to the current date |
| TC_RB_IMP_VAL_004: Import Negative Fixed Float Is Rejected | PASS | Generated import_negative_float.xlsx / Failed: 1 row(s) — Row 2: fixed float that is a negative amount |
| TC_RB_IMP_VAL_007: Import Duplicate Record Is Rejected | PASS | First import: 1 row(s) success / Duplicate import: Failed: 1 row(s) — remaining balance is duplicated / Deleted existing WF-PATTAYA record |
| TC_RB_IMP_VAL_008: Import Wrong Effective Date Format Is Rejected | PASS | Testing import with wrong date format: 24/07/277777 / Failed: 1 row(s) — effective date is wrong format (YYYY-MM-DD) |

---

## Reports

- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-55\output.xml
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-55\log.html
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-55\report.html

---

## Next Steps

All 14 tests passed. No bug handoff files required for this run.
