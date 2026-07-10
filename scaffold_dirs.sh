#!/usr/bin/env bash
# scaffold_dirs.sh — create the full directory skeleton for Cash Office Rebuild
# Run once after cloning. Safe to re-run (mkdir -p and touch are idempotent).

set -euo pipefail

echo "Creating directory tree..."

# Test suites
mkdir -p tests/suites/cash_up
mkdir -p tests/suites/safe_management
mkdir -p tests/suites/user_management

# Keyword resources
mkdir -p tests/resources/keywords

# Locator YAML files
mkdir -p tests/resources/locators

# Variable YAML files
mkdir -p tests/resources/variables

# Python helpers
mkdir -p scripts

# Reports (git-ignored)
mkdir -p reports

# Handoff pipeline
mkdir -p handoff/pending
mkdir -p handoff/inprogress
mkdir -p handoff/done

# Agent prompts
mkdir -p .claude/agents

# Skills
mkdir -p .claude/skills/find-locator
mkdir -p .claude/skills/new-feature
mkdir -p .claude/skills/run-readiness
mkdir -p .claude/skills/spec-to-excel
mkdir -p .claude/skills/sync-automated
mkdir -p .claude/skills/tc-review
mkdir -p .claude/skills/automation-gotchas
mkdir -p .claude/skills/write-a-skill

echo "Creating file stubs..."

# Suite stubs
touch tests/suites/cash_up/cash_up_smoke.robot
touch tests/suites/cash_up/cash_up_regression.robot
touch tests/suites/safe_management/safe_management_smoke.robot
touch tests/suites/safe_management/safe_management_regression.robot
touch tests/suites/user_management/user_management_smoke.robot
touch tests/suites/user_management/user_management_regression.robot

# Keyword resource stubs
touch tests/resources/keywords/common.resource
touch tests/resources/keywords/cash_up_keywords.resource
touch tests/resources/keywords/safe_management_keywords.resource
touch tests/resources/keywords/user_management_keywords.resource

# Locator YAML stubs
touch tests/resources/locators/cash_up_locators.yaml
touch tests/resources/locators/safe_management_locators.yaml
touch tests/resources/locators/user_management_locators.yaml

# Variable YAML stubs
touch tests/resources/variables/common_variables.yaml
touch tests/resources/variables/environments.yaml
touch tests/resources/variables/test_data.yaml

# Script stubs
touch scripts/lint_framework.py
touch scripts/export_excel.py
touch scripts/jira_reporter.py
touch scripts/db_helper.py

echo ""
echo "Directory scaffold complete."
echo "Tree:"
find . -not -path './.git/*' -not -path './reports/*' | sort | sed 's|[^/]*/|  |g'
