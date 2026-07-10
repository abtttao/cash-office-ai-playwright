#!/usr/bin/env python3
"""
Pre-commit linter for Cash Office Rebuild — Robot Framework + Browser library project.

Checks performed on staged .robot and .resource files:
  1. No inline locators (XPath, CSS selectors, id=, text=, role= literals)
  2. No bare Sleep calls (use Wait For Elements State or Wait Until Keyword Succeeds)
  3. No emoji in any staged file
  4. Suite files (.robot) must not import common.resource directly

Run automatically by the pre-commit git hook.
Can also be run manually: python scripts/lint_framework.py
"""
import sys
import re
import subprocess
from pathlib import Path

ERRORS: list[str] = []


def staged_files() -> list[Path]:
    result = subprocess.run(
        ["git", "diff", "--cached", "--name-only", "--diff-filter=ACM"],
        capture_output=True,
        text=True,
    )
    return [Path(f) for f in result.stdout.strip().splitlines() if f]


def check_inline_locators(path: Path, content: str) -> None:
    inline_patterns = [
        (r"xpath=//", "hardcoded XPath literal"),
        (r"css=#[a-zA-Z_-]", "hardcoded CSS id selector"),
        (r"css=\.[a-zA-Z_-]", "hardcoded CSS class selector"),
        (r"\bid\s*=\s*['\"][a-zA-Z]", "hardcoded id= attribute"),
        (r"text\s*=\s*['\"][^'\"]{2,}", "hardcoded text= locator"),
        (r"role\s*=\s*['\"][a-zA-Z]", "hardcoded role= locator"),
        (r"placeholder\s*=\s*['\"]", "hardcoded placeholder= locator"),
    ]
    for pattern, label in inline_patterns:
        for i, line in enumerate(content.splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith("#"):
                continue
            if re.search(pattern, line):
                ERRORS.append(
                    f"{path}:{i}: {label} found inline — move this locator to the "
                    f"feature locators YAML file"
                )


def check_bare_sleep(path: Path, content: str) -> None:
    sleep_pattern = re.compile(r"^\s*Sleep\s+\d", re.IGNORECASE)
    for i, line in enumerate(content.splitlines(), 1):
        if sleep_pattern.match(line):
            ERRORS.append(
                f"{path}:{i}: bare Sleep detected — use "
                "'Wait For Elements State' or 'Wait Until Keyword Succeeds' instead"
            )


def check_emoji(path: Path, content: str) -> None:
    emoji_pattern = re.compile(
        "["
        "\U0001F600-\U0001F64F"
        "\U0001F300-\U0001F5FF"
        "\U0001F680-\U0001F6FF"
        "\U0001F1E0-\U0001F1FF"
        "\U00002700-\U000027BF"
        "\U0001F900-\U0001F9FF"
        "\U0001FA00-\U0001FA6F"
        "\U0001FA70-\U0001FAFF"
        "\U00002600-\U000026FF"
        "]+",
        flags=re.UNICODE,
    )
    for i, line in enumerate(content.splitlines(), 1):
        if emoji_pattern.search(line):
            ERRORS.append(
                f"{path}:{i}: emoji character found — remove all emoji from project files"
            )


def check_direct_common_import(path: Path, content: str) -> None:
    """Suite files (.robot) must not import common.resource directly."""
    if path.suffix != ".robot":
        return
    for i, line in enumerate(content.splitlines(), 1):
        if re.search(r"^\s*Resource\s+.*\bcommon\.resource\b", line, re.IGNORECASE):
            ERRORS.append(
                f"{path}:{i}: suite imports common.resource directly — "
                "import via the feature keyword .resource file instead "
                "(see FRAMEWORK_RULES.md section 3)"
            )


def main() -> None:
    files = staged_files()
    robot_exts = {".robot", ".resource"}

    if not files:
        print("[lint] No staged files to check.")
        return

    for path in files:
        if not path.exists():
            continue
        try:
            content = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue

        check_emoji(path, content)

        if path.suffix in robot_exts:
            check_inline_locators(path, content)
            check_bare_sleep(path, content)
            check_direct_common_import(path, content)

    if ERRORS:
        print("\n[lint] PRE-COMMIT FAILED — fix the following violations before committing:\n")
        for err in ERRORS:
            print(f"  {err}")
        print(f"\n  {len(ERRORS)} violation(s) found.\n")
        sys.exit(1)

    print(f"[lint] All checks passed. ({len(files)} file(s) checked)")


if __name__ == "__main__":
    main()
