---
name: tc-review
description: Map test cases to F01/F02/F03 requirements and surface coverage gaps
trigger_phrases:
  - /tc-review
  - coverage review
  - map TCs to requirements
  - test coverage gaps
tools:
  - Glob
  - Read
  - Grep
---

When invoked, scan all tests/suites/**/*.robot and extract test case names, tags, and suite paths.
Cross-reference against features F01, F02, F03 from CLAUDE.md using the feature folder name
as the mapping key (cash_up = F01, safe_management = F02, user_management = F03).

Produce a coverage matrix table:
  Feature | Total TCs | Smoke TCs | Regression TCs | Jira Coverage | Gaps

Identify and list:
  - Features with zero test cases.
  - Features with smoke tests only (no regression suite).
  - Test cases not tagged to any feature or Jira reference.
  - Jira FINP2P issues in FINP2P tags that do not exist in Jira (if Jira is accessible).

Present the matrix and gap list. Do not create or modify any files without user instruction.
