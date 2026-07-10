## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira issue

---

## Failed Test

- Test Name: TC_RB_VAL_007: Duplicate Record Is Rejected
- Suite File: tests/suites/master_data/remaining_balance_regression.robot
- Run Date: 2026-06-23

---

## Exact Error Message

```
Error: locator.waitFor: Error: strict mode violation: locator('[role=\'dialog\']') resolved to 2 elements:
    1) <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-24" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-28">…</div> aka getByRole('dialog', { name: 'Remaining Balance New/Edit x-' })
    2) <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-30" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-34">…</div> aka getByRole('dialog', { name: 'error x-lg' })

Call log:
  - waiting for locator('[role=\'dialog\']') to be visible
```

---

## Context

The test logged "First record created — now attempting duplicate" and "Deleted existing WF-PATTAYA record" before failure. The locator `[role='dialog']` resolved to two open dialogs (New/Edit + error dialog), causing a strict mode violation. Root cause diagnosis is out of scope for test-runner.
