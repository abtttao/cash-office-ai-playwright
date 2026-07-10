## Pipeline Status: INPROGRESS

- Agent: tc-writer
- Feature: F01 (Paid Out — migrated from old project)
- Jira: N/A
- Blocked on: Real PPE test data (BU name, supplier, supplier_site, th_tax_location, distribution_combination)

---

## What Was Done

Full migration of Paid Out feature from old project
(`GitHub/cash-office`) to new Robot Framework project (`Cash Office Rebuild`).

### Files Created

**Locators (6 YAML files):**
- `tests/resources/locators/paid_out/co_nav_locators.yaml`
- `tests/resources/locators/paid_out/co_choose_bu_locators.yaml`
- `tests/resources/locators/paid_out/co_create_invoice_paid_out_locators.yaml`
- `tests/resources/locators/paid_out/co_pending_invoice_paid_out_locators.yaml`
- `tests/resources/locators/paid_out/co_manage_invoice_paid_out_locators.yaml`
- `tests/resources/locators/paid_out/co_view_invoice_information_paid_out_locators.yaml`

**Keyword Resources (10 .resource files):**
- `tests/resources/keywords/common/cpwebcommon.resource` (port of old cpwebcommon.robot)
- `tests/resources/keywords/navigation/co_nav_page.resource`
- `tests/resources/keywords/navigation/co_choose_bu_page.resource`
- `tests/resources/keywords/pages/paid_out/co_create_invoice_paid_out_page.resource`
- `tests/resources/keywords/pages/paid_out/co_pending_invoice_paid_out_page.resource`
- `tests/resources/keywords/pages/paid_out/co_manage_invoice_paid_out_page.resource`
- `tests/resources/keywords/pages/paid_out/co_view_invoice_information_paid_out_page.resource`
- `tests/resources/keywords/features/paid_out/co_create_invoice_paid_out_feature.resource`
- `tests/resources/keywords/features/paid_out/co_manage_invoice_paid_out_feature.resource`
- `tests/resources/keywords/features/paid_out/co_pending_invoice_paid_out_feature.resource`

**Settings:**
- `tests/resources/settings/paid_out_settings.resource` (import hub, replaces old import.robot)

**Test Suites (2):**
- `tests/suites/paid_out/paid_out_smoke.robot` — TC_SMOKE_PO_001 to TC_SMOKE_PO_005
- `tests/suites/paid_out/paid_out_regression.robot` — TC_REGRESSION_PO_001 to _003

**Test Data:**
- `tests/resources/testdata/paid_out/invoice_data_ppe.yaml` (structure template)

**Credentials Updated:**
- `.env` — added CASH_HO_USER / CASH_HO_PASS / CASH_HOM_USER / CASH_HOM_PASS

### Bugs Fixed During Migration

| Bug | Description | Fix |
|-----|-------------|-----|
| B2 | Verify keywords used `co_create_invoice_paid_in_locator` | Changed to `co_create_invoice_paid_out_locator` |
| B3 | HOM login missing `Verify Login Successful` | Added to all role logins including HOM |
| B6 | `Verify total invoice amount` was commented out | Uncommented in feature keyword |
| B7 | `lbl_total_amount_includeed_vat` typo | Fixed to `lbl_total_amount_included_vat` |
| B9 | 8× `Sleep 3s` in pending invoice page | Replaced with `Wait Until Page Contains Element` / `Wait Until Element Is Visible` |

---

## Blocked On — Human Input Required

### 1. Real PPE Test Data
The regression suites will fail until `invoice_data_ppe.yaml` is populated with real values.
Fill in these fields for `TC_REGRESSION_PO_001` and `TC_SMOKE_PO_001`:

| Field | Where to Find |
|-------|---------------|
| `business_unit` | Log in as StoreUser → Paid Out → Create Invoice, note BU options |
| `supplier` | PPE app → Create Invoice → Supplier field options |
| `supplier_site` | PPE app → Supplier Site dropdown |
| `th_tax_location` | PPE app → TH-Tax Location field |
| `distribution_combination` | PPE app → Lines → Distribution Combination column |
| `vat_code` | PPE app → Lines → VAT Code dropdown options |

### 2. BU Selection Locator (`co_choose_bu_locators.yaml`)
`btn_bu_type: //button[.//span[text()="***replace***"]]` is a best-guess placeholder.
Run `/find-locator` on the BU selection page (after clicking Create Invoice) to verify.

### 3. Approval Flow Accounts in PPE
Confirm HOM account `cashoffice.hom3@gmail.com` can:
- Log in via OneLogin SSO
- See the Paid Out → Pending Invoice page
- Click Approve as final approver

### 4. AM / AGM Role in Approval Chain
The approval chain may include AGM between SM and RMD depending on invoice amount.
Verify the actual approval chain in PPE for the test BU.
Add AGM step to `TC_REGRESSION_PO_001` if needed.
`CASH_AM_USER` is already in `.env` as `cashoffice.am@gmail.com`.

---

## Next Steps

1. Run `/find-locator` for BU selection page
2. Fill `invoice_data_ppe.yaml` with real PPE values
3. Run smoke suite: `python -m robot --include smoke --outputdir reports/ tests/suites/paid_out/`
4. Fix any locator failures (run `/find-locator` per failure)
5. Run regression suite: `python -m robot --include regression --outputdir reports/ tests/suites/paid_out/`
6. If all pass: move this file to `handoff/done/`
