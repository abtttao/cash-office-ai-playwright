## Pipeline Status: PENDING

- Agent: test-data-scout
- Feature: F03 (User and Branch Management) / Master Data
- Jira: FINP2P-670
- Blocked on: Need a store with an existing **Active** Remaining Balance record in PPE database

---

## Task

Find one or more stores (supplier_site, store_number, cost_center, store_type, fixed_float) that have an **Active** Remaining Balance record in the PPE database. The record is needed as a pre-condition for TC_RB_VAL_007.

---

## Business Rule (confirmed 2026-07-09)

Duplicate error fires when:
- New record has same supplier_site + store_number + cost_center + store_type + fixed_float amount
- The system finds a matching **latest Active** record for that store
- Inactive records (future effective_date not yet reached) are NOT checked

Active = record where effective_date ≤ today's date (status shows "Active" in the UI list)

---

## Why This Is Needed

TC_RB_VAL_007 currently creates a WF-PATTAYA record with a future date (Inactive) and tries to duplicate it. Per the confirmed business rule, this will NOT trigger a duplicate error because the pre-condition record is Inactive.

The UI form and Import button both reject past and today dates → Active records cannot be created by automation. Only a pre-existing Active record in PPE can serve as the pre-condition.

---

## Query to Run (read-only via db_helper.py)

```sql
SELECT 
    supplier_site,
    store_number,
    cost_center,
    store_type,
    fixed_float,
    effective_date,
    status
FROM remaining_balance
WHERE status = 'Active'
  AND effective_date <= CURRENT_DATE
ORDER BY effective_date DESC
LIMIT 10;
```

Or if the status column name differs, try:
```sql
SELECT *
FROM remaining_balance
WHERE effective_date <= CURRENT_DATE
ORDER BY effective_date DESC
LIMIT 10;
```

---

## What To Return

1. At least one row: supplier_site, store_number, cost_center, store_type, fixed_float of an Active record
2. Confirm the record shows as "Active" in the PPE UI list at `/data-management/remainingbalance/list`
3. Check that this store does NOT conflict with test stores already in test_data.yaml (WF-PATTAYA, WF-TRAD, WFSP-LARDPRAO)

---

## How to Unblock TC_RB_VAL_007

Once the Active record is confirmed:
1. Update `tests/resources/variables/test_data.yaml` with the new pre-condition store data under key `RB_DUPLICATE_ACTIVE_*`
2. Remove the `skip` tag from TC_RB_VAL_007 in `tests/suites/master_data/remaining_balance_regression.robot`
3. Rewrite the TC body:
   - Pre-condition: verify the Active record exists in list (do NOT delete it)
   - Test: Click New, fill same store data + same fixed_float + new future effective_date
   - Assert: "duplicated" validation error appears
   - Teardown: do NOT delete the Active record (it's live data)
