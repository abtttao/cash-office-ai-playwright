## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira issue

---

## Failed Test

- Test Name: TC_RB_VAL_006: Import Wrong File Type Is Rejected
- Suite File: tests/suites/master_data/remaining_balance_regression.robot
- Run Date: 2026-06-23

---

## Exact Error Message

```
TimeoutError: locator.waitFor: Timeout 5000ms exceeded.
Call log:
  - waiting for locator('[role='dialog']') to be visible
    14 ✗ locator resolved to hidden <div role="dialog" isopen="true" aria-modal="true" id="headlessui-dialog-18" data-headlessui-state="open" aria-labelledby="headlessui-dialog-title-22">…</div>
```

---

## Context

The dialog element resolved but was in a hidden state (`isopen="true"` attribute set but not visually visible to Playwright). The 5000ms visibility timeout expired. Root cause diagnosis is out of scope for test-runner.
