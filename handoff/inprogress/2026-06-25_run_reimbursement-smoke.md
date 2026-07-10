## Pipeline Status: INPROGRESS

- Agent: test-runner
- Feature: N/A (Reimbursement — FINP2P-606)
- Jira: FINP2P-606
- Blocked on: None

## Run Summary

- Suite: tests/suites/reimbursement/reimbursement_smoke.robot
- Executed: 2026-06-25
- Output directory: C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-25_14-13
- Total: 5 | Passed: 1 | Failed: 4

## Per-Test Results

| Test | Result | Key Failure Message |
|---|---|---|
| TC_CO_R10_201: Verify Reimbursement Menu On Homepage | FAIL | TimeoutError: locator.waitFor: Timeout 30000ms exceeded. waiting for locator('//a[contains(normalize-space(),\'Reimbursement\')]') to be visible — resolved to hidden element |
| TC_CO_R10_202: Verify Reimbursement Menu On Sidebar | PASS | — |
| TC_CO_R10_203: Role Store User Cannot See Cash Receipt Button | FAIL | TimeoutError: locator.waitFor: Timeout 30000ms exceeded. waiting for locator('//h2[contains(normalize-space(),\'Reimbursement\')]') to be visible |
| TC_CO_R10_204: Role Supcash Can See Cash Receipt Button | FAIL | TimeoutError: locator.waitFor: Timeout 30000ms exceeded. waiting for locator('//h2[contains(normalize-space(),\'Reimbursement\')]') to be visible |
| TC_CO_R10_205: Role SM Can See Cash Receipt Button | FAIL | TimeoutError: locator.waitFor: Timeout 30000ms exceeded. waiting for locator('//h2[contains(normalize-space(),\'Reimbursement\')]') to be visible |

## Bug Handoffs Created

- handoff/pending/2026-06-25_bug_FINP2P-606_TC_CO_R10_201_homepage-link-hidden.md
- handoff/pending/2026-06-25_bug_FINP2P-606_TC_CO_R10_203_page-heading-timeout.md
- handoff/pending/2026-06-25_bug_FINP2P-606_TC_CO_R10_204_page-heading-timeout.md
- handoff/pending/2026-06-25_bug_FINP2P-606_TC_CO_R10_205_page-heading-timeout.md
