---
name: sync-automated
description: Reconcile the Automated flag in Jira FINP2P against actual Robot Framework suite files
trigger_phrases:
  - /sync-automated
  - sync automated flag
  - reconcile jira automated
  - jira sync
tools:
  - Glob
  - Read
  - Bash
---

When invoked, perform two scans:
  1. Collect all test case names and FINP2P-* tags from tests/suites/**/*.robot.
  2. Query Jira FINP2P for issues where the Automated field is set to Yes.

Produce a diff report with three sections:
  A. Jira issues marked Automated=Yes but no matching .robot test case found.
  B. Robot test cases tagged with a FINP2P key where that Jira issue is not marked Automated=Yes.
  C. Robot test cases with no FINP2P tag at all.

Do not update Jira automatically.
Present the full diff to the user and ask which discrepancies they want to resolve.
Only take action (update Jira or add tags) after explicit per-item confirmation.
