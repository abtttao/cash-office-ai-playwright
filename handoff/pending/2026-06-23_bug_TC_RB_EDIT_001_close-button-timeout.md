## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data - Remaining Balance)
- Jira: N/A
- Blocked on: Human confirmation before filing Jira issue

---

## Bug Report

| Field | Value |
|---|---|
| Test ID | TC_RB_EDIT_001 |
| Test Name | Edit Negative Fixed Float Is Rejected |
| Suite | tests/suites/master_data/remaining_balance_edit_delete_regression.robot |
| Run date | 2026-06-23 |
| Status | FAIL |

---

## Error

```
TimeoutError: locator.waitFor: Timeout 8000ms exceeded.
Call log:
  - waiting for locator('[data-testid=\'button-close\']') to be visible
```

## Last Keyword Before Failure

Click Save JS result: button not found near input

## Execution Log (condensed)

1. Logged in - current URL: https://ppe-cash-office.lotuss.com/home
2. Pre-condition: WF-PATTAYA Inactive record created for edit test
3. Edit form opened for: WF-PATTAYA
4. Click Save JS result: button not found near input
5. Deleted existing WF-PATTAYA record
6. FAIL: timeout waiting for [data-testid='button-close']

## Observed Behaviour

After submitting an edit with a negative fixed float value, the save button was not found
near the input (JS click fallback reported "button not found near input"). The test then
waited for a validation error dialog close button ([data-testid='button-close']) to appear
but it never became visible within 8000ms.

## Expected Behaviour

A validation error dialog should appear rejecting the negative fixed float value, and the
close button [data-testid='button-close'] should be visible within the timeout.

## Hypothesis

Either: (1) the save action did not trigger because the JS click fallback failed to find
the button, so no dialog appeared; or (2) the validation error dialog uses a different
element or the close button locator has changed. Root cause determination is out of scope
for test-runner - refer to locator-inspector or bug-reporter.
