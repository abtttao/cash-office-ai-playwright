---
name: run-readiness
description: Pre-flight gate that validates environment, credentials, locators, and git hooks before test execution
trigger_phrases:
  - /run-readiness
  - ready to run
  - pre-flight check
  - pre-flight gate
tools:
  - Bash
  - Read
  - Glob
---

When invoked, execute the following checks in order and report pass/fail for each:

  1. PPE reachable: HTTP GET https://ppe-cash-office.lotuss.com/ returns 200 or 302.
  2. .env exists and contains all 16 required keys from .env.example.
  3. Locator YAML exists for every suite in tests/suites/**/*.robot (one YAML per feature subfolder).
  4. Pre-commit hook is installed: .git/hooks/pre-commit exists and is executable.
  5. No .env file is staged in git (git diff --cached --name-only must not include .env).
  6. reports/ directory exists and is writable.

Report the result as a checklist. If any check fails, set the gate verdict to BLOCKED and
describe the exact remediation step for each failure.
Do not invoke test-runner if the gate verdict is BLOCKED.
If all checks pass, print: "GATE: PASS — safe to invoke test-runner."
