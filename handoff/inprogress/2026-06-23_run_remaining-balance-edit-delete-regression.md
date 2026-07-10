## Pipeline Status: INPROGRESS

- Agent: test-runner
- Feature: F03 (Master Data - Remaining Balance)
- Jira: N/A
- Blocked on: None

---

## Run Summary

| Field | Value |
|---|---|
| Suite | tests/suites/master_data/remaining_balance_edit_delete_regression.robot |
| Command | python -m robot --outputdir reports/ tests/suites/master_data/remaining_balance_edit_delete_regression.robot |
| Python | C:\Users\TH15010814\OneDrive - Lotus's\Documents\automation_setup3\Python\python.exe (3.13.1) |
| Run date | 2026-06-23 |
| Run time | 17:05:02 – 17:09:53 |
| Total tests | 6 |
| Passed | 5 |
| Failed | 1 |
| Skipped | 0 |
| Overall result | FAIL |

---

## Per-Test Results

| Test ID | Status | Notes |
|---|---|---|
| TC_RB_EDIT_001 | PASS | Negative fixed float rejected — validation dialog confirmed |
| TC_RB_EDIT_002 | PASS | Past effective date rejected — validation dialog confirmed |
| TC_RB_EDIT_003 | PASS | Today effective date rejected — validation dialog confirmed |
| TC_RB_EDIT_004 | PASS | Valid fixed float 500.00 accepted on inactive record |
| TC_RB_EDIT_005 | PASS | Future date (22-AUG-26) accepted on inactive record |
| TC_RB_DEL_001 | FAIL | Login post-auth navigation timeout — Workflow img not found |

---

## Failures Detail

### TC_RB_DEL_001
- Suite: tests/suites/master_data/remaining_balance_edit_delete_regression.robot
- Failing keyword: Verify Login Successful > Wait For Elements State
- Last keyword that succeeded before failure: Login With Credentials (Sleep 5s after submit)
- Error (full):
  TimeoutError: locator.waitFor: Timeout 30000ms exceeded.
  Call log:
    - waiting for locator('xpath=(//img[@alt=\'Workflow\'])[1]')
      - waiting for" https://ppe-cash-office.lotuss.com/" navigation to finish...
      - navigated to "https://ppe-cash-office.lotuss.com/"
- Selector: xpath=(//img[@alt='Workflow'])[1]   state=attached   timeout=30000ms
- Note: The page navigated back to the root URL (/) during the post-login wait — indicates
  a session / authentication failure on this test's browser launch. The five preceding tests
  all logged in successfully; this is the 6th browser instance opened in the same run.
  Network change error (ERR_NETWORK_CHANGED) was also observed in teardown during TC_RB_EDIT_005.
- Click Save JS result logged values: N/A — test did not reach the edit form

---

## Click Save JS Results Logged During Passing Tests

| Test | Log message |
|---|---|
| TC_RB_EDIT_001 | Click Save JS result: clicked depth=2 text=Save visible=false |
| TC_RB_EDIT_002 | Click Save JS result: clicked depth=2 text=Save visible=false |
| TC_RB_EDIT_003 | Click Save JS result: clicked depth=2 text=Save visible=false |
| TC_RB_EDIT_004 | Click Save JS result: clicked depth=2 text=Save visible=false |
| TC_RB_EDIT_005 | Click Save JS result: clicked depth=2 text=Save visible=false |

---

## Reports

- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\output.xml
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\log.html
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\report.html

---

## Next Steps

Bug handoff file created in handoff/pending/ for failed test:
- 2026-06-23_bug_TC_RB_DEL_001_login-timeout-workflow-img.md

---

## Isolated Re-run of TC_RB_DEL_001 (2026-06-23)

TC_RB_DEL_001 was re-run in isolation using:

```
python -m robot --outputdir reports/ --test "TC_RB_DEL_001: Delete Multiple Records Is Rejected"
    tests/suites/master_data/remaining_balance_edit_delete_regression.robot
```

| Field | Value |
|---|---|
| Total tests | 1 |
| Passed | 0 |
| Failed | 1 |
| Overall result | FAIL |

Login succeeded this run (reached /home). The previous login-timeout failure was
eliminated by running the test in isolation. The test reached the delete action and
received a real dialog response.

### Failure detail

- Logged: "Selecting 2 rows for multiple-delete test (row click + Ctrl+click)" — selection ran without MouseButton ValueError
- Dialog text returned by app: `Warning / Unable to complete the transaction. <Thai text> / OK`
- Assertion: `Should Contain    ${dialog_text}    please select one`
- Error: `'...' does not contain 'please select one'`

The failure is a genuine assertion mismatch — the app's delete rejection dialog does
not contain the expected English substring "please select one".

New bug handoff created: 2026-06-23_bug_TC_RB_DEL_001_assertion-mismatch-dialog-text.md

---

## Isolated Run of TC_RB_IMP_VAL_008 (2026-06-24)

Single test run from remaining_balance_regression.robot executed on request.

| Field | Value |
|---|---|
| Suite | tests/suites/master_data/remaining_balance_regression.robot |
| Test | TC_RB_IMP_VAL_008: Import Wrong Effective Date Format Is Rejected |
| Python | C:\Users\TH15010814\OneDrive - Lotus's\Documents\automation_setup3\Python\python.exe |
| Run date | 2026-06-24 |
| Run time | 14:49 |
| Total tests | 1 |
| Passed | 1 |
| Failed | 0 |
| Overall result | PASS |
| Exit code | 0 |

### Console output highlights

- Login succeeded — navigated to https://ppe-cash-office.lotuss.com/home
- Wrong date generated: `24/07/277777`
- Import file generated: `tests\resources\test_files\generated\import_wrong_date_format.xlsx`
- App dialog text: `Import Result / Imported successfully: 0 row(s) Failed: 1 row(s) / Skipped: 0 row(s) / Failed details: - Row 2: Supplier site WF-PATTAYA is enabled to import / add the effective date is wrong format (YYYY-MM-DD).`
- Assertion `Should Contain    ${dialog_text}    Failed: 1` — PASSED

### Reports

- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-49\output.xml
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-49\log.html
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_14-49\report.html

---

## Full Suite Run — remaining_balance_regression.robot (2026-06-24_15-32)

| Field | Value |
|---|---|
| Suite | tests/suites/master_data/remaining_balance_regression.robot |
| Command | python -m robot --outputdir reports\2026-06-24_15-32 tests/suites/master_data/remaining_balance_regression.robot |
| Python | C:\Users\TH15010814\OneDrive - Lotus's\Documents\automation_setup3\Python\python.exe |
| Run date | 2026-06-24 |
| Run time | 15:32 |
| Total tests | 14 |
| Passed | 14 |
| Failed | 0 |
| Skipped | 0 |
| Overall result | PASS |
| Exit code | 0 |

### Per-Test Results

| Test Name | Result |
|---|---|
| TC_RB_VAL_001: Mismatched Master Data Is Rejected | PASS |
| TC_RB_VAL_002: Past Effective Date Is Rejected | PASS |
| TC_RB_VAL_003: Today Effective Date Is Rejected | PASS |
| TC_RB_VAL_004: Negative Fixed Float Is Rejected | PASS |
| TC_RB_VAL_005: Import Wrong Template Is Rejected | PASS |
| TC_RB_VAL_006: Wrong File Types Are Rejected | PASS |
| TC_RB_VAL_007: Duplicate Record Is Rejected | PASS |
| TC_RB_IMP_001: Import Via Valid Template Creates Record | PASS |
| TC_RB_IMP_VAL_001: Import Mismatched Master Data Is Rejected | PASS |
| TC_RB_IMP_VAL_002: Import Past Effective Date Is Rejected | PASS |
| TC_RB_IMP_VAL_003: Import Today Effective Date Is Rejected | PASS |
| TC_RB_IMP_VAL_004: Import Negative Fixed Float Is Rejected | PASS |
| TC_RB_IMP_VAL_007: Import Duplicate Record Is Rejected | PASS |
| TC_RB_IMP_VAL_008: Import Wrong Effective Date Format Is Rejected | PASS |

### Reports

- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_15-32\output.xml
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_15-32\log.html
- C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-24_15-32\report.html
