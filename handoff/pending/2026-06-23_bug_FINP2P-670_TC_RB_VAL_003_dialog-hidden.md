## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira

---

## Test Failure

| Field | Value |
|---|---|
| Test name | TC_RB_VAL_003: Today Effective Date Is Rejected |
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
    13 x locator resolved to hidden <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-24" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-28">...</div>
```

---

## Observed Behaviour

The Headless UI dialog element `headlessui-dialog-24` resolves in the DOM with `isopen="true"` and
`data-headlessui-state="open"` but Playwright's `visible` state check fails for 5 seconds (13
poll attempts). The test submitted a form with today's effective date `23-JUN-26` and expected a
validation error dialog to appear rejecting the same-day date.

---

## Expected Behaviour

A validation/warning dialog should become visually visible after form submission with today's
effective date, so the test can assert it contains the expected date-validation message.

---

## Screenshot

C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\browser\screenshot\fail-screenshot-3.png
