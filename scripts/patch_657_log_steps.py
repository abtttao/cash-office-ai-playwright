"""
patch_657_log_steps.py — add Download Log + Assert Log Contains to every error TC.

Rule correction applied (TC_006 confirmed 2026-07-09):
  "duplicated"  = same Supplier Site + same Fixed Float, ANY status (Active or Inactive)
  "not active"  = same Supplier Site + DIFFERENT Fixed Float + Inactive record

TCs updated:
  TC_002  add log check: mismatch
  TC_003  add log check: earlier
  TC_004  add log check: current date
  TC_005  add log check: negative
  TC_006  fix popup assert + add log: duplicated (same S+F, Inactive confirmed)
  TC_007  add log check: wrong format
  TC_008  add log check: earlier (month 13 parsed as past date by app)
  TC_009  add log check: wrong format
  TC_010  add log check: Row 2+3+4 + mismatch
  TC_011  add log check: Row 2+3+4 + mismatch + earlier + negative
  TC_012  add log check: Row 4 + mismatch; NOT Row 2/3
  TC_013  add log check: Row 2+3 + mismatch + negative + earlier
  TC_014  add log check: mismatch
  TC_016  add specific assert mismatch (already downloads)
  TC_031  fix popup assert + add log: duplicated (same S+F)
  TC_032  fix popup assert + add log: Row 3 + duplicated
  TC_033  fix popup assert + update log: duplicated (replaces not active)
  TC_034  fix popup assert + add log: duplicated (same S+F, different date)
  TC_035  KEEP not active (different Float) + add log check
  TC_036  fix popup assert 2nd upload + add log: Row 2+3 + duplicated
  TC_037  KEEP not active+negative + add Row 2 assertion
  TC_038  add log check before dismiss: mismatch
"""
from pathlib import Path

ROBOT = Path("tests/suites/master_data/remaining_balance_import_error_log.robot")
text = ROBOT.read_text(encoding="utf-8")
original = text
changes = []


def sub(old, new, label):
    global text
    count = text.count(old)
    if count == 0:
        print(f"  SKIP (not found): {label}")
        return
    if count > 1:
        print(f"  WARN ({count} matches): {label} — using first occurrence")
    text = text.replace(old, new, 1)
    changes.append(label)
    print(f"  OK: {label}")


# ══════════════════════════════════════════════════════════════════════════════
# TC_002  mismatch (1 row)
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_003:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_003:",
    "TC_002 log check: mismatch",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_003  past date
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    earlier\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_004:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    earlier\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    earlier\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_004:",
    "TC_003 log check: earlier",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_004  today date
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    current date\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_005:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    current date\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    current date\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_005:",
    "TC_004 log check: current date",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_005  negative float
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    negative\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_006:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Import Result Contains    negative\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    negative\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_006:",
    "TC_005 log check: negative",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_006  Inactive same S+F → "duplicated" (confirmed by test 2026-07-09)
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_007:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    duplicated\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    duplicated\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_007:",
    "TC_006 fix: not active->duplicated + add log check",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_007  invalid day (30-Feb-26) → wrong format
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_008:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    wrong format\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_008:",
    "TC_007 log check: wrong format",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_008  invalid month (month 13) → "earlier" (app parses as past date)
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_009:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    earlier\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_009:",
    "TC_008 log check: earlier",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_009  invalid year (99999) → wrong format
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "# ════",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    wrong format\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "# ════",
    "TC_009 log check: wrong format",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_010  3 rows same mismatch — popup Row 2 only → log must have all 3
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 3\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_011:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 3\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 2\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    Row 4\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_011:",
    "TC_010 log check: Row 2+3+4 + mismatch",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_011  3 rows different errors — popup Row 2 mismatch only → log has all 3
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 3\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_012:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 3\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 2\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    Row 4\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Assert Log Contains    ${log}    earlier\n"
    "    Assert Log Contains    ${log}    negative\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_012:",
    "TC_011 log check: Row 2+3+4 + mismatch+earlier+negative",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_012  2 valid + 1 fail (Row 4) — log: Row 4 only, NOT Row 2/3
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    2    1\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_013:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    2    1\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 4\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Assert Log Not Contains    ${log}    Row 2\n"
    "    Assert Log Not Contains    ${log}    Row 3\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_013:",
    "TC_012 log check: Row 4 + mismatch, NOT Row 2/3",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_013  Row 2: mismatch+neg, Row 3: past — popup Row 2 only → log has both rows
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 2\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Import Result Contains    negative\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "# ════",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 2\n"
    "    Assert Import Result Contains    mismatch\n"
    "    Assert Import Result Contains    negative\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 2\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Assert Log Contains    ${log}    negative\n"
    "    Assert Log Contains    ${log}    earlier\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "# ════",
    "TC_013 log check: Row 2+3 + mismatch+negative+earlier",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_014  button visible check — add log content
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_015:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_015:",
    "TC_014 log check: mismatch",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_016  already downloads — add specific assert
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    ${log_content}=    Click Download Log And Get File Content\n"
    "    Should Not Be Empty    ${log_content}\n"
    "    ...    msg=Downloaded log file is empty — expected error content\n"
    "    Dismiss Import Result Popup\n",
    "    ${log_content}=    Click Download Log And Get File Content\n"
    "    Should Not Be Empty    ${log_content}\n"
    "    ...    msg=Downloaded log file is empty — expected error content\n"
    "    Assert Log Contains    ${log_content}    mismatch\n"
    "    Dismiss Import Result Popup\n",
    "TC_016 add specific mismatch assertion",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_031  Inactive same S+F → "duplicated"
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_032:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    duplicated\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    duplicated\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_032:",
    "TC_031 fix: not active->duplicated + add log",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_032  Intra-file Row 2 pass, Row 3 same S+F → "duplicated"
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    1    1\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_033:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    1    1\n"
    "    Assert Import Result Contains    duplicated\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    duplicated\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_033:",
    "TC_032 fix: not active->duplicated + add log Row 3",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_033  3 rows same S+F: Row 2 pass, Row 3+4 → "duplicated"
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    1    2\n"
    "    Assert Import Result Contains    not active\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    Row 4\n"
    "    Assert Log Contains    ${log}    not active\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_034:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    1    2\n"
    "    Assert Import Result Contains    duplicated\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    Row 4\n"
    "    Assert Log Contains    ${log}    duplicated\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_034:",
    "TC_033 fix: not active->duplicated (popup + log)",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_034  same S+F, different date → "duplicated" (date not in duplicate key)
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_035:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    duplicated\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    duplicated\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_035:",
    "TC_034 fix: not active->duplicated + add log",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_035  same S + DIFFERENT Float (5000 vs 1000000.13) → "not active"
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_036:",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    1\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    not active\n"
    "    Dismiss Import Result Popup\n"
    "\n"
    "    [Teardown]    Cleanup Import Error Log Teardown\n"
    "\n"
    "\n"
    "TC_657_036:",
    "TC_035 add log: not active (KEEP — different float triggers Inactive check)",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_036  second upload: same S+F as Inactive → "duplicated"
# ══════════════════════════════════════════════════════════════════════════════
sub(
    '    # Second upload — same file. First upload records are Inactive → both rows get "not active" error\n'
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    2\n"
    "    Assert Import Result Contains    not active\n"
    "    Assert Download Log Button Visible\n"
    "    Dismiss Import Result Popup\n",
    '    # Second upload — same file. First upload records are Inactive → same S+F → "duplicated" error\n'
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Summary    0    2\n"
    "    Assert Import Result Contains    duplicated\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 2\n"
    "    Assert Log Contains    ${log}    Row 3\n"
    "    Assert Log Contains    ${log}    duplicated\n"
    "    Dismiss Import Result Popup\n",
    "TC_036 fix: not active->duplicated + add log Row 2+3",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_037  Inactive + negative (-500 different from 1000000.13) → "not active" + "negative"
#         Already has log check; add Row 2 assertion
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    not active\n"
    "    Assert Log Contains    ${log}    negative\n"
    "    Assert Log Not Contains    ${log}    duplicated\n",
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    Row 2\n"
    "    Assert Log Contains    ${log}    not active\n"
    "    Assert Log Contains    ${log}    negative\n"
    "    Assert Log Not Contains    ${log}    duplicated\n",
    "TC_037 add Row 2 assertion (KEEP not active — different float)",
)

# ══════════════════════════════════════════════════════════════════════════════
# TC_038  OK closes popup — add log check before dismiss
# ══════════════════════════════════════════════════════════════════════════════
sub(
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Dismiss Import Result Popup\n"
    "    # After dismiss, confirm dialog is gone\n",
    "    Import File And Wait For Result    ${file}\n"
    "    Assert Import Result Contains    Failed: 1\n"
    "    Assert Download Log Button Visible\n"
    "    ${log}=    Click Download Log And Get File Content\n"
    "    Assert Log Contains    ${log}    mismatch\n"
    "    Dismiss Import Result Popup\n"
    "    # After dismiss, confirm dialog is gone\n",
    "TC_038 add log check before dismiss",
)


# ── write back ────────────────────────────────────────────────────────────────
if text == original:
    print("\nNo changes made.")
else:
    ROBOT.write_text(text, encoding="utf-8")
    print(f"\nDone. {len(changes)} change(s) applied:")
    for c in changes:
        print(f"  • {c}")
