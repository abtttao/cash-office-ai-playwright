"""
generate_test_data_657.py — pre-generate all 40 import Excel files for FINP2P-657.

Output: tests/resources/test_files/generated/tc001_*.xlsx ... tc040_*.xlsx

Usage:
    python scripts/generate_test_data_657.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from import_file_generator import create_multi_row_import_file, create_empty_import_file

GEN_DIR = os.path.normpath(os.path.join(
    os.path.dirname(__file__),
    "..", "tests", "resources", "test_files", "generated",
))
os.makedirs(GEN_DIR, exist_ok=True)


def out(filename):
    return os.path.join(GEN_DIR, filename)


# ── Row spec constants ──────────────────────────────────────────────────────────
PA_FUTURE   = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,30,1000000.13"
PA_PAST     = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,-1,1000000.13"
PA_TODAY    = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,0,1000000.13"
PA_NEG      = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,30,-500"
PA_PAST_NEG = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,-1,-500"
PA_TODAY_NEG= "WF-PATTAYA,5004,10054,HYPERMARKET,offset,0,-500"
PA_INV_DAY  = "WF-PATTAYA,5004,10054,HYPERMARKET,text,30-Feb-26,1000000.13"

TR_FUTURE   = "WF-TRAD,5093,10143,HYPERMARKET,offset,30,1000000.13"
TR_PAST     = "WF-TRAD,5093,10143,HYPERMARKET,offset,-1,1000000.13"
TR_TODAY    = "WF-TRAD,5093,10143,HYPERMARKET,offset,0,1000000.13"

LP_FUTURE   = "WFSP-LARDPRAO,6619,15241,SUPERMARKET,offset,30,1000000.13"
LP_MISMATCH = "WFSP-LARDPRAO,6619,99999,SUPERMARKET,offset,30,1000000.13"
LP_NEG      = "WFSP-LARDPRAO,6619,15241,SUPERMARKET,offset,30,-500"
LP_INV_DAY  = "WFSP-LARDPRAO,6619,15241,SUPERMARKET,text,30-Feb-26,1000000.13"
LP_INV_MONTH= "WFSP-LARDPRAO,6619,15241,SUPERMARKET,text,01/13/2026,1000000.13"
LP_INV_YEAR = "WFSP-LARDPRAO,6619,15241,SUPERMARKET,text,01-Jan-99999,1000000.13"
LP_MIS_NEG  = "WFSP-LARDPRAO,6619,99999,SUPERMARKET,offset,30,-500"
LP_MIS_PAST = "WFSP-LARDPRAO,6619,99999,SUPERMARKET,offset,-1,1000000.13"
LP_MIS_TODAY= "WFSP-LARDPRAO,6619,99999,SUPERMARKET,offset,0,1000000.13"
LP_MIS_INV  = "WFSP-LARDPRAO,6619,99999,SUPERMARKET,text,30-Feb-26,1000000.13"
LP_INV_NEG  = "WFSP-LARDPRAO,6619,15241,SUPERMARKET,text,30-Feb-26,-500"
LP_MIS_PAST_NEG = "WFSP-LARDPRAO,6619,99999,SUPERMARKET,offset,-1,-500"
LP_MIS_TODAY_NEG= "WFSP-LARDPRAO,6619,99999,SUPERMARKET,offset,0,-500"

# TC034/035 custom specs
PA_FUTURE_60   = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,60,1000000.13"
PA_FUTURE_5000 = "WF-PATTAYA,5004,10054,HYPERMARKET,offset,30,5000"

# ── Generate files ──────────────────────────────────────────────────────────────
files = [
    # GROUP A — Popup structure
    ("tc001_happy_path.xlsx",              [PA_FUTURE, TR_FUTURE]),
    ("tc002_mismatch.xlsx",                [LP_MISMATCH]),
    ("tc003_past_date.xlsx",               [PA_PAST]),
    ("tc004_today_date.xlsx",              [PA_TODAY]),
    ("tc005_negative_float.xlsx",          [PA_NEG]),
    ("tc006_inactive_not_active.xlsx",     [PA_FUTURE]),     # pre-cond via UI
    ("tc007_invalid_day.xlsx",             [PA_INV_DAY]),
    ("tc008_invalid_month.xlsx",           [LP_INV_MONTH]),
    ("tc009_invalid_year.xlsx",            [LP_INV_YEAR]),
    # GROUP B — Multiple rows: popup shows first failed row only
    ("tc010_three_fail_same.xlsx",         [LP_MISMATCH, LP_MISMATCH, LP_MISMATCH]),
    ("tc011_three_fail_diff.xlsx",         [LP_MISMATCH, TR_PAST, PA_NEG]),
    ("tc012_two_valid_one_fail.xlsx",      [PA_FUTURE, TR_FUTURE, LP_MISMATCH]),
    ("tc013_first_row_two_errors.xlsx",    [LP_MIS_NEG, TR_PAST]),
    # GROUP C — Download Log button
    ("tc014_dl_button_visible.xlsx",       [LP_MISMATCH]),
    ("tc015_success_no_download_btn.xlsx", [PA_FUTURE, TR_FUTURE]),
    ("tc016_download_file.xlsx",           [LP_MISMATCH]),
    ("tc017_filename.xlsx",                [LP_MISMATCH]),
    # GROUP D — Log file content
    ("tc018_log_all_rows.xlsx",            [LP_MISMATCH, LP_MISMATCH, LP_MISMATCH]),
    ("tc019_log_no_success_rows.xlsx",     [PA_FUTURE, LP_MISMATCH]),
    ("tc020_log_format.xlsx",              [LP_MISMATCH]),
    ("tc021_all_six_errors.xlsx",          [LP_MISMATCH, TR_PAST, TR_TODAY,  # pre-cond via UI
                                            LP_NEG, PA_FUTURE, LP_INV_DAY]),
    # GROUP E — Multiple errors per row
    ("tc022_mismatch_past.xlsx",           [LP_MIS_PAST]),
    ("tc023_mismatch_negative.xlsx",       [LP_MIS_NEG]),
    ("tc024_past_negative.xlsx",           [PA_PAST_NEG]),
    ("tc025_three_errors.xlsx",            [LP_MIS_PAST_NEG]),
    ("tc026_mismatch_today.xlsx",          [LP_MIS_TODAY]),
    ("tc027_today_negative.xlsx",          [PA_TODAY_NEG]),
    ("tc028_mismatch_today_negative.xlsx", [LP_MIS_TODAY_NEG]),
    ("tc029_mismatch_invalid_day.xlsx",    [LP_MIS_INV]),
    ("tc030_invalid_day_negative.xlsx",    [LP_INV_NEG]),
    # GROUP F — Duplicate / Not-Active
    ("tc031_inactive_not_active.xlsx",     [PA_FUTURE]),     # pre-cond via UI
    ("tc032_intrafile_not_active.xlsx",    [PA_FUTURE, PA_FUTURE]),
    ("tc033_three_same.xlsx",              [PA_FUTURE, PA_FUTURE, PA_FUTURE]),
    ("tc034_inactive_diff_date.xlsx",      [PA_FUTURE_60]),  # pre-cond via UI
    ("tc035_inactive_same_s_diff_float.xlsx", [PA_FUTURE_5000]),  # pre-cond via UI
    ("tc036_upload_twice.xlsx",            [PA_FUTURE, TR_FUTURE]),
    ("tc037_inactive_negative_float.xlsx", [PA_NEG]),        # pre-cond via UI
    # GROUP G — UI behaviour
    ("tc038_ok_closes_popup.xlsx",         [LP_MISMATCH]),
    ("tc039_popup_stays_after_dl.xlsx",    [LP_MISMATCH]),
]

created = 0
for filename, rows in files:
    path = create_multi_row_import_file(out(filename), *rows)
    print(f"  OK  {filename}  ({len(rows)} row(s))")
    created += 1

# TC_040: empty file (header only)
create_empty_import_file(out("tc040_empty_file.xlsx"))
print("  OK  tc040_empty_file.xlsx  (0 rows — header only)")
created += 1

print(f"\nDone. {created}/40 files written to:\n  {GEN_DIR}")
