## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: N/A (master data — Remaining Balance Import)
- Jira: FINP2P-657
- Blocked on: Human confirmation before filing Jira issue

## Bug Summary

All 39 test cases in the FINP2P-657 suite fail with the same locator error.
The import result dialog is present in the DOM but Playwright cannot interact with it
because the Browser library reports it as visually hidden.

## Error Message (verbatim, first 200 chars)

```
TimeoutError: locator.waitFor: Timeout 30000ms exceeded.
Call log:
  - waiting for locator('[role=\'dialog\']:has([data-testid=\'button-close\'])') to be visible
    57 ? locator resolved to hidden <div role="dialog" isopen="true"
```

## Affected Tests (39 of 40)

| Test ID | Test Name (truncated from console) |
|---|---|
| TC_657_001 | Happy Path — Import 2 rows all valid — success popup ... |
| TC_657_002 | Mismatch master data — popup shows error, Download Log ... |
| TC_657_003 | Past effective date — popup shows error, Download Log ... |
| TC_657_004 | Today effective date — popup shows error, Download Log ... |
| TC_657_005 | Negative fixed float — popup shows error, Download Log ... |
| TC_657_006 | Duplicate Supplier Site (Inactive in DB) — popup shows ... |
| TC_657_007 | Invalid date — day does not exist (30-Feb-26) — popup ... |
| TC_657_008 | Invalid date — month out of range (month 13) — popup s ... |
| TC_657_009 | Invalid date — year out of range (year 99999) — popup ... |
| TC_657_010 | 3 rows all fail same error — popup shows Row 2 error o ... |
| TC_657_011 | 3 rows fail different errors — popup shows Row 2 (mism ... |
| TC_657_012 | 2 valid + 1 invalid — popup shows Imported: 2 Failed: ... |
| TC_657_013 | 2 rows fail — Row 2 has 2 errors, Row 3 has 1 error — ... |
| TC_657_014 | Download Log button visible when import has errors :: ... |
| TC_657_016 | Click Download Log — browser downloads a .txt file suc ... |
| TC_657_017 | Downloaded log filename matches "imported_failed_<time ... |
| TC_657_018 | Log file contains errors for ALL 3 failed rows (not ju ... |
| TC_657_019 | Log file does NOT contain successful rows (mix import) ... |
| TC_657_020 | Log file format — entries follow "- Row N: <EN msg>. < ... |
| TC_657_021 | Log file contains all 6 error types across 6 failed ro ... |
| TC_657_022 | 1 row — mismatch + past date — popup AND log show both ... |
| TC_657_023 | 1 row — mismatch + negative float — popup AND log show ... |
| TC_657_024 | 1 row — past date + negative float — popup AND log sho ... |
| TC_657_025 | 1 row — mismatch + past date + negative (3 errors) — p ... |
| TC_657_026 | 1 row — mismatch + today date — popup AND log show bot ... |
| TC_657_027 | 1 row — today date + negative float — popup AND log sh ... |
| TC_657_028 | 1 row — mismatch + today date + negative (3 errors) — ... |
| TC_657_029 | 1 row — mismatch + invalid day (30-Feb-26) — popup AND ... |
| TC_657_030 | 1 row — invalid day (30-Feb-26) + negative float — pop ... |
| TC_657_031 | Duplicate — Supplier Site Inactive in DB — import reje ... |
| TC_657_032 | Intra-file duplicate — Row 2 succeeds, Row 3 same supp ... |
| TC_657_033 | Intra-file duplicate — 3 rows same supplier: Row 2 pas ... |
| TC_657_034 | Duplicate check by Supplier Site only — different Effe ... |
| TC_657_035 | Duplicate check by Supplier Site only — different Fixe ... |
| TC_657_036 | Upload same file twice — second upload all rows fail a ... |
| TC_657_037 | Duplicate + negative float — popup AND log show both e ... |
| TC_657_038 | Click OK button on import result popup — popup closes ... |
| TC_657_039 | Click Download Log — popup stays open (does not auto-c ... |
| TC_657_040 | Import empty file (header row only) — app does not cra ... |

## Skipped (not a bug — pending dev clarification)

- TC_657_015: Download Log button NOT visible on full success (TBD)
  - Skip reason: TBD: Dev confirmation required for button behaviour on full-success import (FINP2P-657)

## Suite File

tests/suites/master_data/remaining_balance_import_error_log.robot

## Report Files

- reports/output.xml (3 MB — may be partially truncated)
- reports/playwright-log.txt

## Jira Filing Instructions for bug-reporter

File ONE Jira issue under FINP2P-657 (or as a linked sub-task/comment).
Title suggestion: [Automation] Dialog locator hidden — import result popup not visible to Playwright — blocks all 39 TC_657 tests
Severity: Blocker (0 of 39 tests can pass until resolved)
Component: Remaining Balance Import / Master Data
Steps to reproduce: Run any TC_657_* test. The import dialog renders but Playwright's
  waitFor(visible) times out because the dialog element reports as hidden despite
  isopen="true" and data-headlessui-state="open" being present in the DOM.
