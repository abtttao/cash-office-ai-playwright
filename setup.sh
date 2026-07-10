#!/usr/bin/env bash
# setup.sh — one-time bootstrap for Cash Office Rebuild (Linux / Mac / Git Bash on Windows)

set -euo pipefail

echo "==> Cash Office Rebuild — Bootstrap"
echo ""

echo "==> Installing Python dependencies"
pip install -r requirements.txt

echo "==> Initialising Playwright browsers via rfbrowser"
rfbrowser init

echo "==> Creating directory structure"
bash scaffold_dirs.sh

echo "==> Installing git hooks"
mkdir -p .git/hooks

cat > .git/hooks/pre-commit << 'HOOK'
#!/usr/bin/env bash
set -euo pipefail
echo "[pre-commit] Running Robot Framework lint..."
python scripts/lint_framework.py
HOOK
chmod +x .git/hooks/pre-commit

cat > .git/hooks/pre-push << 'HOOK'
#!/usr/bin/env bash
set -euo pipefail

echo "[pre-push] Checking for orphan suites (suite without locator YAML)..."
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
  echo "[pre-push] BLOCKED: $ORPHANS orphan suite(s). Create locator YAML files before pushing."
  exit 1
fi

echo "[pre-push] Checking done-log consistency..."
if ls reports/*.xml 2>/dev/null | grep -q .; then
  if [ -z "$(ls -A handoff/done/ 2>/dev/null)" ]; then
    echo "[pre-push] WARNING: reports/ has XML output but handoff/done/ is empty."
    echo "           Move completed handoff files to handoff/done/ before pushing."
    exit 1
  fi
fi

echo "[pre-push] All checks passed."
HOOK
chmod +x .git/hooks/pre-push

echo "==> Writing .gitignore additions"
if ! grep -q "^\.env$" .gitignore 2>/dev/null; then
  cat >> .gitignore << 'EOF'
.env
reports/
__pycache__/
*.pyc
.pytest_cache/
*.log
EOF
fi

echo ""
echo "Bootstrap complete."
echo ""
echo "Next steps:"
echo "  1. cp .env.example .env  — then fill in all credential values"
echo "  2. Read CLAUDE.md in full"
echo "  3. robot --outputdir reports/ tests/suites/"
