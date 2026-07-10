## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira

---

## Test Failure

| Field | Value |
|---|---|
| Test name | TC_RB_VAL_007: Duplicate Record Is Rejected |
| Suite file | tests/suites/master_data/remaining_balance_regression.robot |
| Run date | 2026-06-23 |
| Tags | master_data, negative, regression, remaining_balance, validation |

---

## Failing Keyword Step

`Assert Validation Error And Dismiss` (owner: co_remaining_balance_page)
  -> `Wait For Elements State` (owner: Browser)
     Selector: `xpath=(//div[@role='dialog'])[last()]`
     Expected state: `visible`
     Timeout: `5s`

---

## Full Error Message

```
TimeoutError: locator.waitFor: Timeout 5000ms exceeded.
Call log:
  - waiting for locator('xpath=(//div[@role=\'dialog\'])[last()]') to be visible
    14 x locator resolved to hidden <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-30" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-34">...</div>
```

---

## Observed Behaviour

The Headless UI dialog element `headlessui-dialog-30` (a third distinct dialog instance, higher ID
than the form dialogs in other tests, suggesting dialog stacking) resolves in the DOM with
`isopen="true"` and `data-headlessui-state="open"` but Playwright's `visible` state check fails
for 5 seconds (14 poll attempts).

The test setup successfully:
1. Deleted any pre-existing WF-PATTAYA record (row not found — clean slate)
2. Created a valid first record (WF-PATTAYA row appeared in table — confirmed PASS)
3. Logged "First record created — now attempting duplicate"
4. Clicked New Button again to open the form for the duplicate attempt
5. Filled the form with identical data
6. Submitted via `Submit Remaining Balance Form`
7. Then failed waiting for the duplicate-rejection error dialog to become visible

The form submission loop (checking `[data-testid='button-close']` with 4s timeout) returned
`${dlg} = False` — the submit confirmation dialog was not visible either, yet the submit button
click itself passed.

---

## Expected Behaviour

A validation/error dialog should become visually visible after submitting a form that duplicates
an existing WF-PATTAYA record, so the test can assert the dialog text.

---

## Screenshot

C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\browser\screenshot\fail-screenshot-8.png
