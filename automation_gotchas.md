# Automation Gotchas — Cash Office Rebuild

Track discovered app behaviours that require special handling in test automation.
Add entries as they are discovered. Never delete an entry — mark it Resolved with a date.

Format for new entries:
```
### <Short title>
- Status: Open | Resolved (YYYY-MM-DD)
- Affects: <feature or All>
- Symptom: <what the test sees>
- Root cause: <what the app is doing>
- Workaround: <keyword or wait strategy to use>
- Jira ref: FINP2P-XX or N/A
```

---

## F01 — Cash-up / End-of-day Reconciliation

### State: Pending discovery — no gotchas logged yet

Items to investigate before writing keywords:

- [ ] Does the cash-up session lock the record after a timeout? If so, what is the timeout duration?
- [ ] Is there a confirmation dialog before submitting a cash-up? Does it auto-close on success?
- [ ] What is the behaviour if another user already has an open session for the same till?
- [ ] Does a page refresh reset an in-progress cash-up form, or does it restore draft state?
- [ ] Are amount fields locale-formatted (Thai locale uses comma as decimal separator — confirm this)?
- [ ] Is there a loading state after submitting that must be waited for before asserting the result?
- [ ] Does the end-of-day screen show historical sessions on the same day, or only the current one?

---

## F02 — Safe Management

### State: Pending discovery — no gotchas logged yet

Items to investigate before writing keywords:

- [ ] Does the safe drop form require a sequential step (open safe first, then create drop) or can a drop be created directly from the safe management page?
- [ ] Is there a maximum safe drop amount that triggers an approval workflow? What is the threshold?
- [ ] Does the safe count page auto-calculate the variance, or is variance entered as a raw value?
- [ ] What happens to an in-progress safe count if the browser session expires mid-entry?
- [ ] Are denominations configurable per branch, or are they global across all branches?
- [ ] After a safe-to-bank transfer is submitted, is there a confirmation step or does it commit immediately?
- [ ] Does the safe balance update in real-time after a drop, or requires a refresh?

---

## F03 — User and Branch Management

### State: Pending discovery — no gotchas logged yet

Items to investigate before writing keywords:

- [ ] Can an admin deactivate a user who currently has an open cash-up session? What error is shown?
- [ ] Is there a propagation delay between user creation and the new user appearing in the cashier login dropdown?
- [ ] Does a branch assignment change take effect immediately, or only on the user's next login?
- [ ] Are role permission changes reflected immediately or on the next session?
- [ ] Is there a maximum number of users per branch enforced at the UI level, or only at the backend?
- [ ] Does the user list paginate? If so, what is the page size and does the search filter server-side or client-side?
- [ ] Can a branch be deleted if it has associated users or cash-up records? What validation is shown?

---

## General / Cross-Feature

### SSO Login — Two-step OneLogin flow
- Status: Documented (2026-06-15)
- Affects: All suites (Suite Setup)
- Symptom: Navigating to https://ppe-cash-office.lotuss.com/ immediately redirects to lotus-dev.onelogin.com
- Root cause: App uses OneLogin SSO. Login is a two-step form: (1) username + Continue, (2) password + Continue
- Locators confirmed: Step 1 = `input[type='text']`, Step 2 = `input[type='password']`, button = `button[type='submit']`
- Workaround: Login keyword handles both steps sequentially. See login_keywords.resource.

### Teal Loading Screen After Login
- Status: Documented (2026-06-15)
- Affects: All suites (Suite Setup — post-login)
- Symptom: After SSO redirect, a solid teal screen with animated "Loading" dots appears for 3-8 seconds
- Root cause: SPA initial bundle load on first authenticated route
- Workaround: Use `Wait Until Page Does Not Contain Element` on the Loading indicator before asserting home page elements
- Note: `Wait For Load State networkidle` alone is NOT sufficient — the loading screen persists after network is idle

### App is SPA (Single Page Application)
- Status: Documented (2026-06-15)
- Affects: All navigation keywords
- Symptom: Clicking nav links does not trigger a full page reload
- Root cause: React/Vue SPA routing — URL changes but no browser navigation event fires
- Workaround: After clicking a nav link, wait for a page-specific element to appear rather than waiting for page load

### Nav Items with Expandable Sub-menus
- Status: Documented (2026-06-15)
- Affects: All feature navigation
- Symptom: Left sidebar icons expand to show sub-links on click (Paid In, Paid Out, Master Data etc.)
- Root cause: Accordion-style sidebar — click icon to expand, click sub-link to navigate
- Workaround: Two-click navigation: (1) click sidebar icon, (2) click sub-link href

### Test Accounts Are Supermarket Format
- Status: Documented (2026-06-18)
- Affects: All Paid Out test cases using .env Gmail accounts
- Root cause: All Gmail test accounts (cashoffice.storeuser@gmail.com etc.) are mapped to a **Supermarket** store, NOT Hypermarket
- Impact on test data:
  - Use SUPER_* variables from test_data.yaml, NOT HYPER_* variables
  - Middle approver is **AM/OM** (cashoffice.am@gmail.com) — NOT AGM
  - Approval limits for Paid Out General: Auto≤1000, SM≤10000, AM/OM≤30000, RMD≤100000
  - Approval limits for Paid Out Utility: Auto≤1000, SM≤20000, AM/OM≤100000, RMD≤200000
- Workaround: Always reference SUPER_* keys when writing test cases with these accounts

### Confirmed Features (discovered 2026-06-15 from live app)
- Paid In: Manage Invoice (/manageinvoicein), Manage Receipt (/managereceipt), Report (/reportpaidin)
- Paid Out: Manage Invoice (/manageinvoiceout), Pending Invoice (/apitadmin), Report (/reportpaidout)
- Master Data: BU and Supplier, Tax Condition, Tax, Approval Limit, and many more
- Master Data ERP: Distribution Combination, Store Number, Supplier Site, Job Code, etc.
- System Configuration: Parameter Configuration, Email Configuration
- Log Management: Export Report Log, Daily API, API Log
- Logged-in user role visible in top-right: "anuwat.bunrueang@lotuss.com | ITAdmin"

### Master Data Globe Icon — Title Attribute Unconfirmed
- Status: Open (2026-06-19)
- Affects: All Master Data navigation keywords
- Symptom: `//li/img[@title="Master Data"]` and `//li/img[@title="Data Management"]` both timeout
- Root cause: Sidebar globe icon title attr unknown; URL prefix is `/data-management/` but img title unconfirmed
- Workaround: Use `Go To ${BASE_URL}/data-management/<sub-path>` for direct URL nav until title is confirmed
- Jira ref: N/A
- TODO: Inspect via /find-locator — hover over globe icon in DevTools to read `title` attribute

### Remaining Balance — URL Confirmed
- Status: Documented (2026-06-19)
- Affects: Master Data > Remaining Balance
- URL: `/data-management/remainingbalance/list`
- Sub-menu label text: "Remaining Balance" (English, confirmed from live app screenshot)
- Accessible to: ITAdmin role confirmed

### Capture Page Screenshot — Wrong Library
- Status: Resolved (2026-06-19)
- Affects: Any suite migrated from SeleniumLibrary to Browser library
- Symptom: `No keyword with name 'Capture Page Screenshot' found`
- Root cause: `Capture Page Screenshot` is SeleniumLibrary; project uses Browser (Playwright)
- Workaround: Use `Take Screenshot` instead

### Remaining Balance Form — Plain Text Inputs, Not Comboboxes
- Status: Resolved (2026-06-19)
- Affects: Master Data > Remaining Balance > New/Edit form
- Symptom: Searching for combobox/dropdown options on Supplier Site, Store Number, Cost Center, Store Type fields produces no results; timeout on `li[role='option']`
- Root cause: These fields are plain `<input type="text" name="...">` (Vue component with `form-control flex-grow pr-2` class), NOT headlessui-combobox. The list-page search filters use headlessui-combobox; the modal form does not.
- Workaround: Use `Fill Text` directly on the `input[name='...']` selector. No dropdown interaction needed.
- Name attributes (stable): `suppliersite`, `storeNumber`, `costCenter`, `storeType`
- Jira ref: N/A

### Remaining Balance Form — Date Picker (v-calendar)
- Status: Documented (2026-06-19)
- Affects: Master Data > Remaining Balance > New/Edit form — Effective Date field
- Root cause: Date picker uses the v-calendar Vue component. Has two inputs:
  - `[data-testid='date-value']` (hidden) — internal ISO date
  - `[data-testid='date-display']` (visible, placeholder "dd-mmm-yy") — user-facing
- Workaround: Click `[data-testid='date-display']`, use `Fill Text` with the uppercase formatted date, then press Enter. Format: `DD-MMM-YY` uppercase (e.g. "19-JUL-26"). Generate with `%d-%b-%y` then `Convert To Upper Case`.
- Jira ref: N/A

### Remaining Balance Form — Fixed Float Input
- Status: Documented (2026-06-19)
- Affects: Master Data > Remaining Balance > New/Edit form — Fixed Float field
- Root cause: Number input uses class `form-control-number w-full`, no `name`/`id`/`data-testid`. Default value "0.00".
- Workaround: Use `Fill Text    //input[contains(@class,'form-control-number')]    ${amount}`. Browser library's `Fill Text` clears the field before typing.
- Jira ref: N/A

### Remaining Balance Form — Save/Cancel Button Selectors
- Status: Resolved (2026-06-19)
- Affects: Master Data > Remaining Balance > New/Edit form
- Root cause: Both buttons have `data-testid="base-button"` (non-unique); `button:has-text('Save')` matches 2 elements (list page has another Save-like button). Must scope to dialog.
- Workaround: `xpath=//div[@role='dialog']//button[@data-testid='base-button'][1]` for Save. `xpath=//div[@role='dialog']//button[normalize-space()='Cancel']` for Cancel.
- Jira ref: N/A

### Remaining Balance — Delete Flow: Two Dialogs
- Status: Documented (2026-06-19)
- Affects: Master Data > Remaining Balance > Delete action
- Flow: Click Delete → Dialog 1 "Confirmation / Are you sure?" [Proceed][Cancel] → click Proceed → Dialog 2 "Information / Deleted successfully" [OK] OR "Warning / Unable to complete" [OK]
- Root cause: App uses two-step feedback for delete (confirm then result). All action buttons use `data-testid='button-close'`.
- Workaround: Loop up to 2 times: wait for `[data-testid='button-close']`, click it, sleep 1s. Break if dialog not found.
- Note: Active records with existing transactions cannot be deleted — Warning dialog appears instead of success.
- Jira ref: N/A

### Remaining Balance — Field Validation: costcenter and storenumber not match
- Status: Documented (2026-06-19)
- Affects: Master Data > Remaining Balance > New/Edit form
- Symptom: Save fails with error dialog "costcenter and storenumber not match"
- Root cause: Backend validates that Store Number and Cost Center must be a valid pair in the store master table. Free-text inputs accept any value but server rejects invalid combos.
- Workaround: Use known valid pairs from the database. Confirmed valid: WF-PATTAYA/5004/10054/HYPERMARKET.
- Jira ref: N/A

### Browser Library Screenshot Location
- Status: Resolved (2026-06-19)
- Affects: All suites using Browser library
- Symptom: `Take Screenshot` keyword saves to `reports/browser/screenshot/robotframework-browser-screenshot-N.png`, NOT to `reports/selenium-screenshot-N.png`
- Root cause: Browser library (Playwright) uses its own sub-directory under the output dir.
- Workaround: Look in `reports/browser/screenshot/` for screenshots from Browser library suites.
- Jira ref: N/A

### Remaining Balance — Validation Error Dialog Locator (Resolved 2026-06-23)
- Status: Resolved (2026-06-23)
- Affects: TC_RB_VAL_001 through TC_RB_VAL_007
- Root cause: All Save validation errors appear as a Headless UI overlay dialog ON TOP of the open form dialog. Two `[role='dialog']` elements are in the DOM simultaneously — strict mode rejects the selector.
- Error dialog structure: `?` icon, title ("Warning" or "error"), English + Thai message text, "OK" button
- Error dialog testid: `[data-testid='button-close']` for the dismiss/OK button
- Form modal X button testid: `[data-testid='button-close-modal']` (different — this is the key distinction)
- Workaround: Use `css=[role='dialog']:has([data-testid='button-close'])` to target only the error overlay. Wait on `[data-testid='button-close']` visibility before reading text.
- Actual error messages confirmed from live app (2026-06-23):
  - Mismatch: "The supplier site, store number, cost center, and store type mismatch master data in the database."
  - Past date: contains "earlier than the current date"
  - Today date: contains "current date"
  - Negative float: contains "negative"
  - Duplicate: contains "duplicated"
  - Wrong file type (import): contains "file type"
- Jira ref: FINP2P-670

### Remaining Balance — Import Button Selector Unverified
- Status: Open (2026-06-23)
- Affects: TC_RB_VAL_005, TC_RB_VAL_006
- Symptom: `[data-testid='button-import']` is estimated from the button naming pattern; not confirmed from live DOM
- Root cause: Import button not yet inspected
- Workaround: Run /find-locator before enabling TC_RB_VAL_006; update `btn_import` in co_remaining_balance_locators.yaml
- Jira ref: FINP2P-670

### Remaining Balance — TC_RB_VAL_005 Needs Wrong Template File
- Status: Open (2026-06-23)
- Affects: TC_RB_VAL_005 (import wrong template)
- Root cause: Correct import template not downloaded yet; cannot create a "wrong template" variant without the original
- Workaround: (1) Download correct template from app Import dialog. (2) Delete a header column. (3) Save as tests/resources/test_files/wrong_template.xlsx. (4) Remove `skip` tag from TC_RB_VAL_005.
- Jira ref: FINP2P-670

### Remaining Balance — Activated / Duplicated Error Matrix (Revised 2026-07-09)
- Status: Open — App bug logged (TC_031-036 return "duplicated" instead of "activated")
- Affects: FINP2P-657 Group F TCs (TC_031-037), TC_RB_VAL_007

**Confirmed (2026-07-09 — Dev confirmed):**

1. **All imported records are ALWAYS Inactive.** Import alone cannot produce an Active record.
   Active status requires multiple manual UI flows (admin activation).

2. **"activated" error** (`Assert Import Result Contains    activated`):
   - Trigger: Supplier Site already has ANY Inactive record in DB (regardless of Float value)
   - Error message: "Supplier site XXX has not been activated yet.
     ไม่สามารถ import / add รายการได้ เนื่องจากรายการล่าสุดยังไม่เปิดใช้งาน."
   - Keyword to search: `activated`
   - Applies to: second upload attempt OR intra-file duplicate row

3. **"duplicated" error** (`Assert Import Result Contains    duplicated`):
   - Trigger: Supplier Site + Fixed Float matches an existing **Active** record
   - Cannot automate: Active records require manual UI activation → SKIP in automation
   - Error message: contains "duplicated"

4. **"negative" short-circuits "activated"**: When import row has negative float AND Inactive record exists,
   only "negative" error fires. "activated" check does not run.

**App Bug (2026-07-09):**
TC_657_031–036 all return "duplicated" instead of "activated" even when pre-condition is Inactive.
This is a confirmed app bug. TCs have been updated with `known_bug` + `skip` tags pending fix.

**Full outcome table:**

| Existing record in DB | Import row | Expected result |
|---|---|---|
| No record | any | SUCCESS |
| Inactive (any S, any F) | same Supplier Site, valid float | `"activated"` error |
| Inactive (any S, any F) | same Supplier Site, negative float | `"negative"` error only (short-circuits) |
| Active (same S+F) | same S, same F | `"duplicated"` error (cannot automate — needs manual setup) |
| Any | different Supplier Site | SUCCESS |

**Intra-file (within same batch):**
- Row 2 imports → Inactive record created
- Row 3+ same Supplier Site → finds Inactive → `"activated"` error

**How to assert in Robot Framework:**
- `Assert Import Result Contains    activated` — any scenario where Inactive pre-condition exists (import × 2, intra-file)
- `Assert Import Result Contains    negative` — negative float (Inactive pre-condition suppressed by negative check)
- `Assert Import Result Contains    duplicated` — Active pre-condition only (SKIP — cannot automate)

**Impact on FINP2P-657 Group F TCs (revised 2026-07-09):**
- TC031-036: All tagged `known_bug skip` — correct assertion = `activated`, app currently returns `duplicated`
- TC037: `Assert Import Result Contains    negative` only — negative check short-circuits activated check
- TC_RB_VAL_007: Still BLOCKED — needs Active pre-condition (cannot automate). Route to test-data-scout.
- Jira ref: FINP2P-657

### Remaining Balance — Edit Form Save Button: DOM Dialog Accumulation (Resolved 2026-06-23)
- Status: Resolved (2026-06-23)
- Affects: All edit test cases (TC_RB_EDIT_001–005)
- Symptom: `Click element when ready` on `btn_save` (`xpath=//div[@role='dialog']//button[@data-testid='base-button'][1]`) finds 23 elements, all hidden. Timeout after 10s.
- Root cause: Each Add form submit + delete confirm leaves hidden dialog elements in the DOM. The XPath matches buttons across ALL dialogs (visible + hidden). Position `[1]` resolves to a hidden old-dialog button, not the current edit form's button.
- Additional: When an invalid value is entered (negative float, past date, today's date), the app hides the Save button client-side. The button IS in the DOM but `offsetParent === null`. JS `.click()` still fires the Vue handler even on hidden buttons.
- Workaround: Use `Click Save In Edit Form` keyword which uses `Evaluate JavaScript` to walk up from `inp_fixed_float` to find the nearest `button[data-testid='base-button']` and `.click()` it directly — works regardless of CSS visibility and regardless of which dialog container is used.
- Jira ref: FINP2P-655 / FINP2P-611

### Remaining Balance — Delete Multi-Row Selection: No Checkboxes (Documented 2026-06-23)
- Status: Documented (2026-06-23)
- Affects: TC_RB_DEL_001
- Symptom: `//table//tbody//tr[1]//input[@type='checkbox']` — no checkboxes found in table rows. Timeout.
- Root cause: Table uses click-to-select row mechanism. Multi-select uses Ctrl+Click (no checkbox inputs in DOM).
- Workaround: Click row 1, then `Keyboard Key    down    Control` + Click row 2 + `Keyboard Key    up    Control`. Note: `modifiers=Control` as named argument to `Click` keyword is NOT supported — it gets treated as the `button` positional arg and throws `MouseButton` ValueError.
- Delete error message (live app, 2026-06-23): "Unable to complete the transaction." followed by Thai text. Jira spec said "...please select one" in English — the Thai portion is the "select one" equivalent. Assert on "Unable to complete" (confirmed English prefix).
- Jira ref: FINP2P-655

### Remaining Balance — Import Result Popup: Confirmed Structure (FINP2P-657)
- Status: Resolved (2026-07-08)
- Affects: remaining_balance_import_error_log.robot — all 40 TCs
- Root cause: Confirmed from live run fail-screenshots (2026-07-08 run).
- Confirmed dialog structure:
  - Title bar: "Import Result"
  - Summary line: "Imported successfully: X row(s) Failed: Y row(s)" (NOT "Imported: X Failed: Y")
  - Error detail block: "Failed details:\n- Row N: <error message in English and Thai>"
  - Buttons when Failed > 0: "Download Log" (grey/outlined) + "OK" (teal)
  - Buttons when Failed = 0: "OK" only (no Download Log)
  - Close X button in top right corner (data-testid likely `button-close-modal`)
  - OK button data-testid: `button-close` (follows same pattern as all other app dialogs)
- Locator `css=[role='dialog']:has([data-testid='button-close'])` is CONFIRMED WORKING
- Fix applied: `Assert Import Summary` now checks "Imported successfully: ${imported}" (not "Imported: ${imported}")
- Jira ref: FINP2P-657

### Remaining Balance — Download Log Button Selector (FINP2P-657)
- Status: Resolved (2026-07-08)
- Affects: remaining_balance_import_error_log.robot — any TC clicking or checking Download Log button
- Root cause: Button labeled "Download Log" confirmed from live screenshots; actual data-testid unknown (not `button-download-log`)
- Fix applied: Updated locator from `css=[role='dialog'] [data-testid='button-download-log']` to `css=[role='dialog'] button:has-text('Download Log')` (Playwright text selector — stable regardless of testid)
- TODO: Inspect DOM in live app to find actual data-testid and update to testid-based selector for robustness
- Jira ref: FINP2P-657

### Remaining Balance — Import Result Dialog: [role='dialog'] Hidden to Playwright Despite isopen="true" (FINP2P-657)
- Status: Resolved (2026-07-08)
- Affects: remaining_balance_import_error_log.robot — all 39 active TCs (root cause of 0/39 pass in run 2)
- Symptom: `Wait For Elements State    css=[role='dialog']:has([data-testid='button-close'])    visible` times out after 30s. Playwright error: "locator resolved to hidden <div role='dialog' isopen='true' aria-modal='true'..."
- Root cause: The Import Result popup uses Headless UI's Dialog component (`isopen="true"`, `data-headlessui-state="open"`). Playwright evaluates the `[role='dialog']` CONTAINER as "hidden" despite it being fully visible on screen. The container likely has CSS properties (opacity transition, clip-path, or a zero-size overflow ancestor) that Playwright's visibility algorithm interprets as hidden while the inner content renders visually.
- Key distinction: The same `[data-testid='button-close']` OK button INSIDE the dialog IS visible to Playwright. Only the dialog wrapper itself fails the visibility check.
- Fix applied (2026-07-08):
  - `Import File And Wait For Result`: changed wait from `lbl_import_result visible` to `btn_dialog_action visible` (inner OK button — Playwright evaluates it correctly)
  - `Dismiss Import Result Popup`: changed post-click wait from `lbl_import_result hidden` to `btn_dialog_action hidden` (waits for OK button to disappear = dialog closed)
- Note: `Get Text    lbl_import_result` still works correctly — Playwright can read text from non-visible elements. Only state-wait assertions are affected.
- Jira ref: FINP2P-657

### Remaining Balance — Download Log Filename: Property Assignment Not Caught by setAttribute Interceptor (FINP2P-657)
- Status: Resolved (2026-07-08)
- Affects: TC_657_017 only
- Symptom: `_Assert Download Filename Captured` retried 10x, `window.__dlFilename` stayed empty. TC_657_016 (blob content capture) PASSED in the same run — the download itself works.
- Root cause: The app sets the download filename via `el.download = value` (IDL property assignment), NOT via `el.setAttribute('download', value)`. The original JS interceptor only overrode `setAttribute`, so property assignment was never caught.
- Fix applied (2026-07-08): Replaced `document.createElement` + `setAttribute` interceptor with `HTMLAnchorElement.prototype.download` setter override via `Object.defineProperty`. Both mechanisms are now active for full coverage.
- Jira ref: FINP2P-657

### Remaining Balance — TC015: Download Log button absent on full success
- Status: Resolved (2026-07-09) — confirmed by Dev
- Affects: TC_657_015
- Confirmed behaviour: Download Log button does NOT appear when all rows import successfully (Failed = 0). Only the OK button is shown.
- Fix applied: Removed `skip` tag, implemented TC with `Assert Download Log Button Not Visible` after full-success import (same pattern as TC_657_001).
- Jira ref: FINP2P-657

Items still to investigate:
- [ ] What is the session timeout duration? Does a warning dialog appear before expiry?
- [ ] What HTTP status / UI response occurs on login failure (wrong password)?
- [ ] Are toast notifications used for success/error feedback on Remaining Balance save? How long do they persist?
- [ ] What is the exact `title` attribute on the globe/Master Data sidebar icon?
