## Pipeline Status: PENDING

- Agent: N/A (human setup task)
- Feature: N/A
- Jira: N/A
- Blocked on: None — all steps are self-contained

---

## Bootstrap Checklist — Pipeline Setup

Complete these steps in order. Check each box when done.
Move this file to handoff/done/ when all boxes are checked and the first smoke run passes.

---

### Step 1: Environment

- [ ] Run `.\setup.ps1` (Windows) or `bash setup.sh` (Linux/Mac)
- [ ] Confirm `rfbrowser init` completed without errors and Chromium/Firefox are installed
- [ ] Copy `.env.example` to `.env` and fill in all 16 credential variables
- [ ] Verify the PPE app is reachable: https://ppe-cash-office.lotuss.com/
- [ ] Confirm all four user roles can log in successfully (Admin, Manager, Cashier, Auditor)

---

### Step 2: Documentation Review

- [ ] Read CLAUDE.md in full — pay attention to the Agent Roster and Stop-and-Ask Loop
- [ ] Read FRAMEWORK_RULES.md in full — confirm agreement with all 9 rule sections
- [ ] Read automation_gotchas.md — acknowledge the investigation items and assign owners

---

### Step 3: Feature Scaffolding

- [ ] Run `/new-feature` for F01 (Cash-up / End-of-day Reconciliation)
- [ ] Run `/new-feature` for F02 (Safe Management)
- [ ] Run `/new-feature` for F03 (User and Branch Management)
- [ ] Confirm each feature has all four artifacts: suite stub, keyword resource stub, locator YAML stub, handoff file

---

### Step 4: Locator Discovery

- [ ] For F01: log into PPE as Cashier and run `/find-locator` for each primary action element on the cash-up page
- [ ] For F02: log in as Manager and run `/find-locator` for safe drop and safe count page elements
- [ ] For F03: log in as Admin and run `/find-locator` for user create, edit, and branch assignment elements
- [ ] Verify all locator YAML files have at least 5 entries before running any suite

---

### Step 5: First Run

- [ ] Run `/run-readiness` — confirm gate verdict is PASS before proceeding
- [ ] Run smoke suite: `robot --include smoke --outputdir reports/ tests/suites/cash_up/`
- [ ] Open `reports/report.html` and confirm the report renders correctly
- [ ] If any tests fail, create bug handoff files in handoff/pending/ and invoke bug-reporter

---

### Step 6: Gotchas and Jira

- [ ] After exploring each feature in PPE, fill in at least two entries per section in automation_gotchas.md
- [ ] Run `/spec-to-excel` and share `reports/tc_tracker_<date>.xlsx` with the PM
- [ ] Tag each .robot test case with its FINP2P Jira story reference
- [ ] Run `/sync-automated` to reconcile the Automated flag in Jira

---

## Notes

- Pipeline bootstrapped: 2026-06-15
- Target environment: PPE — https://ppe-cash-office.lotuss.com/
- Jira board: https://lotusretails.atlassian.net/browse/FINP2P
- Robot Framework version: 7.x with Browser library (Playwright)
- Python: 3.11+
