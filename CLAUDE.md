# Cash Office Rebuild — Master Instruction File

## Read This First

Load these documents in order at the start of every work session:

1. **CLAUDE.md** (this file) — project context, agents, skills, handoff system
2. **FRAMEWORK_RULES.md** — coding law; every generated file must comply
3. **automation_gotchas.md** — known app behaviour quirks; consult before writing any keyword

---

## Project Overview

| Item | Value |
|---|---|
| Project | Cash Office Rebuild |
| System | Cash Office management web application for Lotus's retail operations |
| Environment | PPE (Pre-Production Environment) |
| App URL | https://ppe-cash-office.lotuss.com/ |
| Test Framework | Robot Framework 7.x + Browser library (Playwright) |
| Language | Python 3.11+ |
| Database | PostgreSQL (psycopg2) |
| Jira Board | https://lotusretails.atlassian.net/browse/FINP2P |

### Roles and Credentials

Store credentials in `.env` at the project root. This file must never be committed.
Load with `python-dotenv` or export variables before running tests.

| Role | User Env Var | Pass Env Var | Access Scope |
|---|---|---|---|
| Admin | CASH_ADMIN_USER | CASH_ADMIN_PASS | Full access — all branches, all configuration, all records |
| Manager | CASH_MGR_USER | CASH_MGR_PASS | Own branch — approvals, team cashier records, reports |
| Cashier | CASH_CASHIER_USER | CASH_CASHIER_PASS | Own till — data entry, own cash-up sessions only |
| Auditor | CASH_AUDITOR_USER | CASH_AUDITOR_PASS | Read-only across all branches — no write operations |

Create `.env` by copying `.env.example` and filling in the values:

```
CASH_ADMIN_USER=your_admin_username
CASH_ADMIN_PASS=your_admin_password
CASH_MGR_USER=your_manager_username
CASH_MGR_PASS=your_manager_password
CASH_CASHIER_USER=your_cashier_username
CASH_CASHIER_PASS=your_cashier_password
CASH_AUDITOR_USER=your_auditor_username
CASH_AUDITOR_PASS=your_auditor_password
CASH_DB_HOST=your_postgres_host
CASH_DB_PORT=5432
CASH_DB_NAME=your_db_name
CASH_DB_USER=your_db_user
CASH_DB_PASS=your_db_password
JIRA_BASE_URL=https://lotusretails.atlassian.net
JIRA_PROJECT_KEY=FINP2P
JIRA_API_TOKEN=your_jira_api_token
JIRA_USER_EMAIL=your_jira_email
```

---

## Features in Scope

| ID | Feature | Description | Status |
|---|---|---|---|
| F01 | Cash-up / End-of-day Reconciliation | Counting cash drawers, reconciling against POS totals | Planned |
| F02 | Safe Management | Safe drops, safe counts, safe-to-bank transfers | Planned |
| F03 | User and Branch Management | Creating users, assigning branches, managing permissions | Planned |

---

## How to Install and Run

### One-time Setup (Windows)

```powershell
.\setup.ps1
```

### One-time Setup (Linux / Mac / Git Bash)

```bash
bash setup.sh
```

Both scripts install Python dependencies, Playwright browsers, and git hooks.

### Manual Install (if setup fails)

```bash
pip install -r requirements.txt
rfbrowser init
```

### Run All Tests

```bash
robot --outputdir reports/ tests/suites/
```

### Run a Single Feature Suite

```bash
robot --outputdir reports/ tests/suites/cash_up/
robot --outputdir reports/ tests/suites/safe_management/
robot --outputdir reports/ tests/suites/user_management/
```

### Run by Tag

```bash
robot --include smoke --outputdir reports/ tests/suites/
robot --include regression --outputdir reports/ tests/suites/
robot --exclude skip --outputdir reports/ tests/suites/
```

### View Reports

```
reports/report.html    # pass/fail summary
reports/log.html       # step-by-step execution log
```

---

## Project Structure

```
cash-office-rebuild/
  CLAUDE.md                              # This file
  FRAMEWORK_RULES.md                     # Coding law
  automation_gotchas.md                  # Known app quirks
  requirements.txt                       # Python dependencies
  .env                                   # Credentials (never commit)
  .env.example                           # Credential template (safe to commit)
  setup.sh                               # One-time bootstrap (Linux/Mac)
  setup.ps1                              # One-time bootstrap (Windows)
  scaffold_dirs.sh                       # Create directory skeleton
  scripts/
    lint_framework.py                    # Pre-commit linter
    export_excel.py                      # TC-tracker export helper
    jira_reporter.py                     # Jira result comment poster
    db_helper.py                         # PostgreSQL read-only query helper
  tests/
    suites/
      cash_up/
        cash_up_smoke.robot
        cash_up_regression.robot
      safe_management/
        safe_management_smoke.robot
        safe_management_regression.robot
      user_management/
        user_management_smoke.robot
        user_management_regression.robot
    resources/
      keywords/
        common.resource                  # Login, navigation, shared utilities
        cash_up_keywords.resource
        safe_management_keywords.resource
        user_management_keywords.resource
      locators/
        cash_up_locators.yaml
        safe_management_locators.yaml
        user_management_locators.yaml
      variables/
        common_variables.yaml
        environments.yaml
  handoff/
    pending/                             # Planned, not started
    inprogress/                          # Picked up, mid-flight
    done/                                # Full pipeline PASS, reference only
  reports/                               # Robot output (git-ignored)
  .claude/
    agents/
      tc-writer.md
      locator-inspector.md
      test-data-scout.md
      code-reviewer.md
      test-runner.md
      bug-reporter.md
    skills/
      find-locator/skill.md
      new-feature/skill.md
      run-readiness/skill.md
      spec-to-excel/skill.md
      sync-automated/skill.md
      tc-review/skill.md
      automation-gotchas/skill.md
      write-a-skill/skill.md
```

---

## Agent Roster

Agents have strict lane boundaries. An agent that needs something outside its lane must stop and
return a handoff file — it must NOT attempt the out-of-lane work.

| Agent | Trigger | Responsibility | Must NOT |
|---|---|---|---|
| tc-writer | New feature spec or Jira story | Write .robot suites from spec | Run tests, touch locator YAML, file Jira |
| locator-inspector | "Element not found" or missing locator YAML entry | Inspect live PPE app, write YAML entry | Write test logic, file bugs |
| test-data-scout | "No test data" or data question | Query PostgreSQL read-only, verify records | Modify DB, write test code |
| code-reviewer | PR ready or .robot / .resource file changed | Review against FRAMEWORK_RULES.md | Run tests, auto-fix code |
| test-runner | "Run suite X" instruction | Execute robot command, parse output | Diagnose app bugs, edit code |
| bug-reporter | Confirmed failure from test-runner | File Jira issue under FINP2P after confirmation | File without confirmation, fix code |

---

## Skill System

Invoke with `/skill-name` in any session. Skills guide you through a structured workflow.

| Skill | When to Use |
|---|---|
| /find-locator | An element has no locator entry or its locator broke |
| /new-feature | Scaffolding a new feature — creates suite stub, keyword resource stub, locator YAML stub |
| /run-readiness | Pre-flight gate before executing tests — checks env, data, locators, and hooks |
| /spec-to-excel | Generate Excel TC tracker from current .robot suite files |
| /sync-automated | Reconcile Automated flag in Jira FINP2P vs. actual .robot suites |
| /tc-review | Map test cases to F01/F02/F03 requirements, surface coverage gaps |
| /automation-gotchas | Surface known timing and state issues for a given feature |
| /write-a-skill | Author a new skill correctly with front-matter and body |

---

## Handoff System

All agent work travels through the handoff pipeline. Never delete a handoff file — only move it forward.

### Folders

| Folder | Meaning |
|---|---|
| handoff/pending/ | Planned work, not yet started |
| handoff/inprogress/ | Picked up by an agent, mid-flight |
| handoff/done/ | Full pipeline PASS — reference only |

### File Naming Convention

```
YYYY-MM-DD_<type>_<subject>.md
```

Types: `feature`, `bug`, `setup`, `review`, `data`

Examples:
```
2026-06-15_setup_pipeline-bootstrap.md
2026-06-20_feature_cash-up-smoke.md
2026-06-22_bug_FINP2P-41_safe-drop-validation.md
2026-06-25_data_cashier-records-for-regression.md
```

### Required Header Block

Every handoff file must begin with this block:

```markdown
## Pipeline Status: PENDING | INPROGRESS | DONE

- Agent: <agent name that owns it>
- Feature: <F01 / F02 / F03 or N/A>
- Jira: <FINP2P-XX or N/A>
- Blocked on: <human input needed, or None>
```

---

## Stop-and-Ask Loop

This rule is non-negotiable. It applies to every agent and to the orchestrator.

> An agent must stop and return a handoff file the moment it is blocked on
> information that only a human can provide: a credential, a data record that
> does not exist, a product decision, or an undocumented app behaviour. The
> agent must NOT theorize, guess, or attempt a workaround. It records what it
> found, what it needs, and the exact question to ask, then exits.

### Fix Budget Rule

> Each confirmed failure gets exactly one fix budget. The agent inspects the
> live application or asks the human for the missing fact. It then applies one
> targeted fix. If the fix does not resolve the failure, the agent files a
> handoff and exits — it does not attempt a second theory.

---

## Post-Workflow Cleanup Checklist

After every agent run, verify:

- [ ] reports/ contains log.html and report.html for this run
- [ ] Any FAILED tests have a corresponding handoff file in handoff/pending/
- [ ] Jira issues were filed (or confirmed not needed) by bug-reporter
- [ ] New .robot suites are registered in the Excel TC tracker (run /spec-to-excel)
- [ ] Locator YAML files contain entries for every keyword called in new suites
- [ ] No hardcoded selectors in .robot or .resource files (pre-commit hook enforces this)
- [ ] Handoff files are in the correct folder (pending / inprogress / done)
- [ ] .env is not staged in git

---

## Rules for Claude

1. Read CLAUDE.md, FRAMEWORK_RULES.md, and automation_gotchas.md at every session start.
2. Stay in the lane of the active agent. If you need another agent's output, create a handoff file and stop.
3. Never run `robot` (or any test execution command) unless you are acting as test-runner.
4. Never write locator values inline in .robot or .resource files. All locators go in YAML.
5. Never weaken an assertion without a Jira reference in a comment on the same line.
6. Never commit .env, reports/, or __pycache__/.
7. Stop and ask rather than guess when app behaviour is ambiguous. Record the answer in automation_gotchas.md.
8. The orchestrator asks the human early. Subagents inherit this rule.
9. Do not invent test data. Use test_data.yaml or db_helper.py.
10. A DONE handoff requires: suite passes, code-reviewer PASS verdict, and Jira updated.
