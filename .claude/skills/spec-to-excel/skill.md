---
name: spec-to-excel
description: Generate an Excel TC tracker spreadsheet from the current Robot Framework suite files
trigger_phrases:
  - /spec-to-excel
  - generate TC tracker
  - export test cases
  - build tracker
tools:
  - Glob
  - Read
  - Bash
---

When invoked, run: python scripts/export_excel.py

The script scans tests/suites/**/*.robot, extracts all test case names and [Tags], and writes
reports/tc_tracker_<today>.xlsx with columns:
  TC ID | Feature | Suite File | Test Case Name | Tags | Automated | Jira Ref

Jira Ref is auto-populated from any tag matching the pattern FINP2P-*.

After the script completes, print the output file path and the total test case count.
If no .robot files are found, stop and remind the user to run /new-feature first.
Do not open or modify the Excel file after creation — hand the path back to the user.
