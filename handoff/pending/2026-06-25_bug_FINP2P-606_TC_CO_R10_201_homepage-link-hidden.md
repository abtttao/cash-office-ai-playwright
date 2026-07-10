## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: N/A (Reimbursement — FINP2P-606)
- Jira: FINP2P-606
- Blocked on: Human confirmation before filing Jira issue

## Bug Details

- Test: TC_CO_R10_201: Verify Reimbursement Menu On Homepage
- Suite: tests/suites/reimbursement/reimbursement_smoke.robot
- Run date: 2026-06-25
- Output directory: C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports\2026-06-25_14-13

## Error Message (exact, first 200 chars)

```
TimeoutError: locator.waitFor: Timeout 30000ms exceeded.
Call log:
  - waiting for locator('//a[contains(normalize-space(),'Reimbursement')]') to be visible
    60 ? locator resolved to hidden <a class="" data-v-d06823
```

## Locator Involved

- Locator pattern: `//a[contains(normalize-space(),'Reimbursement')]`
- Failure type: ELEMENT HIDDEN (locator resolved but element is hidden — not a missing locator)
- Note: The `<a>` tag was found but has `hidden` state. The homepage Reimbursement quick-access card is not rendered visibly for the SUPCASH role at the time of check.

## Suggested Jira Summary

`[Smoke] TC_CO_R10_201 — Reimbursement homepage link resolves but is hidden (SUPCASH role)`

## Action Required

Bug-reporter agent must confirm with human before filing. Do NOT auto-file.
