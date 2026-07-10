---
name: new-feature
description: Scaffold all automation artifacts for a new Cash Office feature in one step
trigger_phrases:
  - /new-feature
  - scaffold feature
  - new feature scaffold
  - create feature
tools:
  - Write
  - Read
  - Edit
---

When invoked, ask the user for: (1) the feature name (snake_case, e.g. variance_reporting),
(2) the feature ID (F04, F05, etc.), and (3) the Jira epic or story reference if known.

Create the following files with correct header stubs (no implementation, no locator values):
  - tests/suites/<feature>/<feature>_smoke.robot
  - tests/suites/<feature>/<feature>_regression.robot
  - tests/resources/keywords/<feature>_keywords.resource
  - tests/resources/locators/<feature>_locators.yaml
  - handoff/pending/<date>_feature_<feature>.md

Each file must use the import structure from FRAMEWORK_RULES.md section 3.
The locators YAML must contain a comment header and placeholder keys with empty values.
The handoff file must use the standard Pipeline Status header block from CLAUDE.md.
After creation, print the list of files created and remind the user to run /find-locator next.
