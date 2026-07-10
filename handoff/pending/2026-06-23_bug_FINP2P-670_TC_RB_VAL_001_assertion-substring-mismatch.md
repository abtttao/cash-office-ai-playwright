## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: F03 (Master Data — Remaining Balance)
- Jira: FINP2P-670
- Blocked on: Human confirmation before filing Jira issue

---

## Bug Report — TC_RB_VAL_001 Assertion Substring Mismatch

### Test

TC_RB_VAL_001: Mismatched Master Data Is Rejected

Suite: tests/suites/master_data/remaining_balance_regression.robot

Run: Re-run #3, 2026-06-23

### Error Type

AssertionError

### Error Message (first 200 chars)

```
Expected "not match" but dialog text was: ?
Warning
The supplier site, store number, cost center, and store type mismatch master data in the database.
```

### Full Validation Dialog Text Log Line

```
Validation dialog text: ?
Warning
The supplier site, store number, cost center, and store type mismatch master data in the database. ������ supplier site, store number, cost center ��� store type ���ç�Ѻ�ҹ������.
OK
```

### Failing Keyword Step

The assertion inside `Assert Validation Error And Dismiss` (or equivalent keyword) checks that
the dialog text contains the substring `not match`. The actual dialog text uses the word `mismatch`
(one word), which does not contain the two-word substring `not match`.

### Observation

The application dialog was successfully reached and its text was captured — the app is behaving.
The failure is an assertion substring mismatch: `not match` vs. `mismatch`.

This may be either:
1. A test defect — the expected substring in the .robot suite is wrong and should be `mismatch`, OR
2. An application defect — the dialog wording was changed from a previous version that said
   "does not match" to the current "mismatch", and the Jira story requires the old wording.

Human confirmation is required before filing: is this a test fix (wrong expected string) or an
app bug (dialog wording regression)?

### Suggested Jira Summary (pending confirmation)

TC_RB_VAL_001 FAIL: validation dialog text contains "mismatch" but test asserts "not match" —
confirm whether this is a test defect or app dialog wording regression.
