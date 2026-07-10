# setup.ps1 — one-time bootstrap for Cash Office Rebuild (Windows PowerShell)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "==> Cash Office Rebuild — Bootstrap"
Write-Host ""

Write-Host "==> Installing Python dependencies"
pip install -r requirements.txt

Write-Host "==> Initialising Playwright browsers via rfbrowser"
rfbrowser init

Write-Host "==> Creating directory structure"
$dirs = @(
    "tests/suites/cash_up",
    "tests/suites/safe_management",
    "tests/suites/user_management",
    "tests/resources/keywords",
    "tests/resources/locators",
    "tests/resources/variables",
    "scripts",
    "reports",
    "handoff/pending",
    "handoff/inprogress",
    "handoff/done",
    ".claude/agents",
    ".claude/skills/find-locator",
    ".claude/skills/new-feature",
    ".claude/skills/run-readiness",
    ".claude/skills/spec-to-excel",
    ".claude/skills/sync-automated",
    ".claude/skills/tc-review",
    ".claude/skills/automation-gotchas",
    ".claude/skills/write-a-skill"
)
foreach ($d in $dirs) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

Write-Host "==> Installing git hooks"
New-Item -ItemType Directory -Force -Path ".git/hooks" | Out-Null

$preCommitContent = @'
#!/usr/bin/env bash
set -euo pipefail
echo "[pre-commit] Running Robot Framework lint..."
python scripts/lint_framework.py
'@
Set-Content -Path ".git/hooks/pre-commit" -Value $preCommitContent -Encoding utf8

$prePushContent = @'
#!/usr/bin/env bash
set -euo pipefail

echo "[pre-push] Checking for orphan suites..."
ORPHANS=0
shopt -s globstar 2>/dev/null || true
for suite in tests/suites/**/*.robot; do
  [ -f "$suite" ] || continue
  feature=$(basename "$(dirname "$suite")")
  locator_file="tests/resources/locators/${feature}_locators.yaml"
  if [ ! -f "$locator_file" ]; then
    echo "  ORPHAN: $suite has no matching $locator_file"
    ORPHANS=$((ORPHANS + 1))
  fi
done
if [ "$ORPHANS" -gt 0 ]; then
  echo "[pre-push] BLOCKED: $ORPHANS orphan suite(s). Create locator YAML files first."
  exit 1
fi
echo "[pre-push] All checks passed."
'@
Set-Content -Path ".git/hooks/pre-push" -Value $prePushContent -Encoding utf8

Write-Host "==> Writing .gitignore additions"
$gitignorePath = ".gitignore"
$additions = @(".env", "reports/", "__pycache__/", "*.pyc", ".pytest_cache/", "*.log")
if (Test-Path $gitignorePath) {
    $existing = Get-Content $gitignorePath
    foreach ($line in $additions) {
        if ($existing -notcontains $line) {
            Add-Content -Path $gitignorePath -Value $line
        }
    }
} else {
    Set-Content -Path $gitignorePath -Value ($additions -join "`n") -Encoding utf8
}

Write-Host ""
Write-Host "Bootstrap complete."
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Copy .env.example to .env and fill in all credential values"
Write-Host "  2. Read CLAUDE.md in full"
Write-Host "  3. robot --outputdir reports/ tests/suites/"
