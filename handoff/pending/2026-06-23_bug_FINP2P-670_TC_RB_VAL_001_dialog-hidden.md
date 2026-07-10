## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira

---

## Test Failure

| Field | Value |
|---|---|
| Test name | TC_RB_VAL_001: Mismatched Master Data Is Rejected |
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
    14 x locator resolved to hidden <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-24" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-28">...</div>
```

---

## Observed Behaviour

The Headless UI dialog element `headlessui-dialog-24` resolves in the DOM with `isopen="true"` and
`data-headlessui-state="open"` but Playwright's `visible` state check fails for 5 seconds (14
poll attempts). The dialog is present but CSS-hidden from Playwright's perspective. The test
expected a validation error dialog to appear after submitting a form with cost center `99999` that
does not match store number `5004` in the database.

---

## Expected Behaviour

A validation/warning dialog should become visually visible after form submission with mismatched
master data, so the test can read its text and assert it contains "not match".

---

## Screenshot

C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\browser\screenshot\fail-screenshot-1.png
