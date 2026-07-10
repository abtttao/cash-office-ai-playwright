## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira

---

## Test Failure

| Field | Value |
|---|---|
| Test name | TC_RB_VAL_006: Import Wrong File Type Is Rejected |
| Suite file | tests/suites/master_data/remaining_balance_regression.robot |
| Run date | 2026-06-23 |
| Tags | import, master_data, regression, remaining_balance, validation |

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
    14 x locator resolved to hidden <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-16" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-20">...</div>
```

---

## Observed Behaviour

The Headless UI dialog element `headlessui-dialog-16` (different instance than the form dialogs —
likely the import result dialog) resolves in the DOM with `isopen="true"` and
`data-headlessui-state="open"` but Playwright's `visible` state check fails for 5 seconds (14
poll attempts). The test successfully:
1. Opened the Remaining Balance list page
2. Called `Promise To Upload File` for the wrong-type file
3. Clicked `[data-testid='button-import']`
4. Waited 2 seconds after upload
5. Then failed waiting for the error dialog to become visible

The import action completes (upload and click both PASS) but the resulting validation dialog
is CSS-hidden to Playwright.

---

## Expected Behaviour

A validation/warning dialog should become visually visible after uploading a .txt file to an Excel
import endpoint, so the test can assert the dialog contains "file type".

---

## Screenshot

C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\browser\screenshot\fail-screenshot-5.png
