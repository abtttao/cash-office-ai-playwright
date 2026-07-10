## Pipeline Status: DONE

- Agent: test-runner
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: None

---

## Run Summary (Re-run #4 — FINAL, 2026-06-23)

| Metric | Value |
|---|---|
| Suite | tests/suites/master_data/remaining_balance_regression.robot |
| Tag filter | --include regression |
| Run date | 2026-06-23 |
| Total tests | 7 |
| Passed | 6 |
| Failed | 0 |
| Skipped | 1 |

**Suite verdict: PASS**

---

## Per-Test Results (Re-run #4 — FINAL)

| Test | Result | Notes |
|---|---|---|
| TC_RB_VAL_001: Mismatched Master Data Is Rejected | PASS | Dialog text captured and assertion passed |
| TC_RB_VAL_002: Past Effective Date Is Rejected | PASS | |
| TC_RB_VAL_003: Today Effective Date Is Rejected | PASS | |
| TC_RB_VAL_004: Negative Fixed Float Is Rejected | PASS | |
| TC_RB_VAL_005: Import Wrong Template Is Rejected | SKIP | Tagged skip — wrong_template.xlsx not yet created |
| TC_RB_VAL_006: Import Wrong File Type Is Rejected | PASS | |
| TC_RB_VAL_007: Duplicate Record Is Rejected | PASS | Teardown deleted WF-PATTAYA record successfully |

No failures. No new bug handoff files created.

---

## Reports

- Log:    C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\log.html
- Report: C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\report.html
- Output: C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\output.xml

---

## Historical Run Log

| Run | Passed | Failed | Skipped | Outcome |
|---|---|---|---|---|
| Re-run #1 | 0 | 6 | 1 | FAIL — dialog hidden / strict mode |
| Re-run #2 | 0 | 6 | 1 | FAIL — invalid XPath locator |
| Re-run #3 | 5 | 1 | 1 | FAIL — TC_RB_VAL_001 assertion substring mismatch |
| Re-run #4 | 6 | 0 | 1 | PASS — all tests green |

---

## Bug Handoff Files Created (Re-run #1, superseded)

- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_001_dialog-hidden.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_002_dialog-hidden.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_003_dialog-hidden.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_004_dialog-hidden.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_006_dialog-hidden.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_007_dialog-hidden.md

## Bug Handoff Files Created (Re-run #2, superseded)

- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_001_invalid-xpath-locator.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_002_invalid-xpath-locator.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_003_invalid-xpath-locator.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_004_invalid-xpath-locator.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_006_invalid-xpath-locator.md
- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_007_invalid-xpath-locator.md

## Bug Handoff Files Created (Re-run #3, superseded by Re-run #4 PASS)

- handoff/pending/2026-06-23_bug_FINP2P-670_TC_RB_VAL_001_assertion-substring-mismatch.md
