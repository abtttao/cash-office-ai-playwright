## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data - Remaining Balance)
- Jira: N/A
- Blocked on: Human confirmation before filing Jira issue

---

## Bug Report

| Field | Value |
|---|---|
| Test ID | TC_RB_EDIT_003 |
| Test Name | Edit Today Effective Date Is Rejected |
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
4. Changing effective date to today: 23-JUN-26
5. Click Save JS result: button not found near input
6. Deleted existing WF-PATTAYA record
7. FAIL: timeout waiting for [data-testid='button-close']

## Observed Behaviour

After submitting an edit with today's effective date (23-JUN-26), the save button was not
found near the input (JS click fallback reported "button not found near input"). The test
then waited for a validation error dialog close button ([data-testid='button-close']) to
appear but it never became visible within 8000ms.

## Expected Behaviour

A validation error dialog should appear rejecting today's effective date, and the close
button [data-testid='button-close'] should be visible within the timeout.
