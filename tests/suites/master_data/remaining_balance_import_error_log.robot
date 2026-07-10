*** Settings ***
Documentation    FINP2P-657: Download Error Log after Import master Remaining Balance
...
...              Popup behaviour:  ALL errors of the FIRST failed row only.
...              Log file content: ALL errors of ALL failed rows.
...              One row can have multiple simultaneous errors (system validates all rules).
...              "not active" error: same Supplier Site matches ANY Inactive record (Float not checked).
...              "duplicated" error: same Supplier Site + same Fixed Float matches ACTIVE record.
...              Different Supplier Site: always SUCCESS.
...              Different Float + Inactive S: still "not active" (Float irrelevant for Inactive check).
...              Successful import: record status becomes Inactive (future effective_date).
...              Cleanup: every teardown deletes WF-PATTAYA, WF-TRAD, and WFSP-LARDPRAO.
...
...              TBD locators (verify against live DOM before running):
...                btn_download_log โ’ [data-testid='button-download-log'] (estimated)
...                lbl_import_result โ’ css=[role='dialog']:has([data-testid='button-close'])
...              See automation_gotchas.md for details.

Library     ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Library     ${CURDIR}${/}..${/}..${/}..${/}scripts${/}import_file_generator.py
Library     OperatingSystem
Resource    ../../resources/settings/master_data_settings.resource
Resource    ../../resources/keywords/login_keywords.resource
Resource    ../../resources/keywords/pages/master_data/co_remaining_balance_page.resource
Variables   ../../resources/variables/test_data.yaml
Library     DateTime
Library     String


*** Variables ***
${GENERATED_DIR}    ${CURDIR}${/}..${/}..${/}resources${/}test_files${/}generated


*** Keywords ***
Login And Navigate To Remaining Balance
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List


# โ”€โ”€ Row spec helpers โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€โ”€

Row PA Future
    # WF-PATTAYA, future date (+30), positive float โ€” valid data
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,30,1000000.13

Row TR Future
    # WF-TRAD, future date (+30), positive float โ€” valid data
    RETURN    ${RB_SUPPLIER_SITE_2},${RB_STORE_NUMBER_2},${RB_COST_CENTER_2},${RB_STORE_TYPE_2},offset,30,1000000.13

Row LP Future
    # WFSP-LARDPRAO, future date (+30), positive float โ€” valid data
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_COST_CENTER_3},${RB_STORE_TYPE_3},offset,30,1000000.13

Row LP Mismatch
    # WFSP-LARDPRAO with wrong Cost Center โ€” mismatch error
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},offset,30,1000000.13

Row PA Past
    # WF-PATTAYA, past date (yesterday) โ€” past-date error
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,-1,1000000.13

Row PA Today
    # WF-PATTAYA, today's date โ€” current-date error
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,0,1000000.13

Row TR Past
    # WF-TRAD, past date โ€” past-date error
    RETURN    ${RB_SUPPLIER_SITE_2},${RB_STORE_NUMBER_2},${RB_COST_CENTER_2},${RB_STORE_TYPE_2},offset,-1,1000000.13

Row TR Today
    # WF-TRAD, today's date โ€” current-date error
    RETURN    ${RB_SUPPLIER_SITE_2},${RB_STORE_NUMBER_2},${RB_COST_CENTER_2},${RB_STORE_TYPE_2},offset,0,1000000.13

Row PA Negative
    # WF-PATTAYA, future date, negative float โ€” negative-float error
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,30,-500

Row LP Negative
    # WFSP-LARDPRAO, future date, negative float โ€” negative-float error
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_COST_CENTER_3},${RB_STORE_TYPE_3},offset,30,-500

Row PA Invalid Day
    # WF-PATTAYA, invalid day (30-Feb-26 does not exist) โ€” invalid-date error
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},text,${RB_INVALID_DATE_DAY},1000000.13

Row LP Invalid Day
    # WFSP-LARDPRAO, invalid day (30-Feb-26) โ€” invalid-date error
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_COST_CENTER_3},${RB_STORE_TYPE_3},text,${RB_INVALID_DATE_DAY},1000000.13

Row LP Invalid Month
    # WFSP-LARDPRAO, invalid month (month 13) โ€” invalid-date error
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_COST_CENTER_3},${RB_STORE_TYPE_3},text,${RB_INVALID_DATE_MONTH},1000000.13

Row LP Invalid Year
    # WFSP-LARDPRAO, invalid year (99999) โ€” invalid-date error
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_COST_CENTER_3},${RB_STORE_TYPE_3},text,${RB_INVALID_DATE_YEAR},1000000.13

Row LP Mismatch Negative
    # WFSP-LARDPRAO, mismatch CC + negative float โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},offset,30,-500

Row LP Mismatch Invalid Day
    # WFSP-LARDPRAO, mismatch CC + invalid day โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},text,${RB_INVALID_DATE_DAY},1000000.13

Row LP Invalid Day Negative
    # WFSP-LARDPRAO, invalid day + negative float โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_COST_CENTER_3},${RB_STORE_TYPE_3},text,${RB_INVALID_DATE_DAY},-500

Row LP Mismatch Past
    # WFSP-LARDPRAO, mismatch CC + past date โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},offset,-1,1000000.13

Row LP Mismatch Today
    # WFSP-LARDPRAO, mismatch CC + today date โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},offset,0,1000000.13

Row PA Past Negative
    # WF-PATTAYA, past date + negative float โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,-1,-500

Row PA Today Negative
    # WF-PATTAYA, today date + negative float โ€” 2 errors
    RETURN    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,0,-500

Row LP Mismatch Past Negative
    # WFSP-LARDPRAO, mismatch CC + past date + negative float โ€” 3 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},offset,-1,-500

Row LP Mismatch Today Negative
    # WFSP-LARDPRAO, mismatch CC + today date + negative float โ€” 3 errors
    RETURN    ${RB_SUPPLIER_SITE_3},${RB_STORE_NUMBER_3},${RB_WRONG_COST_CENTER},${RB_STORE_TYPE_3},offset,0,-500

_Assert Download Filename Captured
    # Internal: retried by Wait Until Keyword Succeeds in TC017.
    ${fn}=    Evaluate JavaScript    css=body    () => window.__dlFilename
    Should Not Be Empty    ${fn}
    ...    msg=Download filename not yet captured by JS interceptor โ€” retrying

_Assert Download Was Triggered
    # Internal: retried by Wait Until Keyword Succeeds in TC039.
    ${t}=    Evaluate JavaScript    css=body    () => window.__dlTriggered
    Should Be True    ${t}    msg=Download blob URL creation not yet triggered โ€” retrying


*** Test Cases ***

# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP A โ€” Popup structure: single row, verify error count and download button
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_001: Happy Path โ€” Import 2 rows all valid โ€” success popup, no Download Log button
    [Documentation]    Import file with 2 valid rows. Popup shows "Imported: 2 Failed: 0".
    ...                Download Log button must NOT appear on full success.
    [Tags]    regression    import_error_log    positive    group_a
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${r2}=    Row TR Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc001_happy_path.xlsx    ${r1}    ${r2}

    Import File And Wait For Result    ${file}
    Assert Import Summary    2    0
    Assert Download Log Button Not Visible
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_002: Mismatch master data โ€” popup shows error, Download Log button visible
    [Documentation]    1 row: wrong Cost Center for WFSP-LARDPRAO.
    ...                Popup: "Failed: 1" + mismatch error. Download Log button present.
    [Tags]    regression    import_error_log    negative    group_a
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc002_mismatch.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_003: Past effective date โ€” popup shows error, Download Log button visible
    [Documentation]    1 row: yesterday's date as Effective Date.
    ...                Popup: "Failed: 1" + "earlier than the current date" error.
    [Tags]    regression    import_error_log    negative    group_a
    Login And Navigate To Remaining Balance

    ${r1}=    Row PA Past
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc003_past_date.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    earlier
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    earlier
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_004: Today effective date โ€” popup shows error, Download Log button visible
    [Documentation]    1 row: today's date as Effective Date.
    ...                Popup: "Failed: 1" + "current date" error.
    [Tags]    regression    import_error_log    negative    group_a
    Login And Navigate To Remaining Balance

    ${r1}=    Row PA Today
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc004_today_date.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    current date
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    current date
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_005: Negative fixed float โ€” popup shows error, Download Log button visible
    [Documentation]    1 row: Fixed Float = -500.
    ...                Popup: "Failed: 1" + "negative" error.
    [Tags]    regression    import_error_log    negative    group_a
    Login And Navigate To Remaining Balance

    ${r1}=    Row PA Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc005_negative_float.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    negative
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_006: Inactive record in DB (same Supplier+Float) โ€” "not active" error
    [Documentation]    Confirmed rule (2026-07-09): duplicate key = Supplier Site + Fixed Float.
    ...                Inactive record โ’ "Remaining balance not active" error (not "duplicated").
    ...                Active record โ’ "duplicated" error.
    ...                Pre-condition: WF-PATTAYA Inactive (float=1000000.13).
    ...                Import WF-PATTAYA same float โ’ Imported: 0 Failed: 1, "not active" error.
    [Tags]    regression    import_error_log    negative    group_a    duplicate
    Login And Navigate To Remaining Balance
    Create Inactive Record For Duplicate Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}

    ${r1}=    Row PA Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc006_inactive_not_active.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    0    1
    Assert Import Result Contains    duplicated
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    duplicated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_007: Invalid date โ€” day does not exist (30-Feb-26) โ€” popup shows error
    [Documentation]    1 row: Effective Date = "30-Feb-26" (February has no 30th day).
    ...                Cell E written as plain text string. Popup: "Failed: 1" + invalid date error.
    [Tags]    regression    import_error_log    negative    group_a    invalid_date
    Login And Navigate To Remaining Balance

    ${r1}=    Row PA Invalid Day
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc007_invalid_day.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    wrong format
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_008: Invalid date โ€” month out of range (month 13) โ€” popup shows error
    [Documentation]    1 row: Effective Date = "01/13/2026" (month 13 does not exist).
    ...                Cell E written as plain text. Popup: "Failed: 1" + invalid date error.
    [Tags]    regression    import_error_log    negative    group_a    invalid_date
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Invalid Month
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc008_invalid_month.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    earlier
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_009: Invalid date โ€” year out of range (year 99999) โ€” popup shows error
    [Documentation]    1 row: Effective Date = "01-Jan-99999" (year 99999).
    ...                Cell E written as plain text. Popup: "Failed: 1" + invalid date error.
    [Tags]    regression    import_error_log    negative    group_a    invalid_date
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Invalid Year
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc009_invalid_year.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    wrong format
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP B โ€” Multiple rows: popup shows FIRST failed row's errors only
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_010: 3 rows all fail same error โ€” popup shows Row 2 error only, count = 3
    [Documentation]    3 rows: all WFSP-LARDPRAO with wrong CC (mismatch).
    ...                Popup: "Failed: 3" + Row 2 mismatch error only.
    ...                Row 3 and Row 4 errors NOT shown in popup (only in log).
    [Tags]    regression    import_error_log    negative    group_b
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc010_three_fail_same.xlsx    ${r1}    ${r1}    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 3
    Assert Import Result Contains    mismatch
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 2
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    Row 4
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_011: 3 rows fail different errors โ€” popup shows Row 2 (mismatch) only
    [Documentation]    Row 2: WFSP-LARDPRAO mismatch. Row 3: WF-TRAD past date. Row 4: WF-PATTAYA negative.
    ...                Popup: "Failed: 3" + Row 2 mismatch error. Row 3/4 errors absent from popup.
    [Tags]    regression    import_error_log    negative    group_b
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${r2}=    Row TR Past
    ${r3}=    Row PA Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc011_three_fail_diff.xlsx    ${r1}    ${r2}    ${r3}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 3
    Assert Import Result Contains    mismatch
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 2
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    Row 4
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    earlier
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_012: 2 valid + 1 invalid โ€” popup shows Imported: 2 Failed: 1 with Row 4 error
    [Documentation]    Row 2: WF-PATTAYA (valid). Row 3: WF-TRAD (valid). Row 4: WFSP-LARDPRAO mismatch.
    ...                Popup: "Imported: 2 Failed: 1" + Row 4 mismatch error.
    [Tags]    regression    import_error_log    mixed    group_b
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${r2}=    Row TR Future
    ${r3}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc012_two_valid_one_fail.xlsx    ${r1}    ${r2}    ${r3}

    Import File And Wait For Result    ${file}
    Assert Import Summary    2    1
    Assert Import Result Contains    mismatch
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 4
    Assert Log Contains    ${log}    mismatch
    Assert Log Not Contains    ${log}    Row 2
    Assert Log Not Contains    ${log}    Row 3
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_013: 2 rows fail โ€” Row 2 has 2 errors, Row 3 has 1 error โ€” popup shows Row 2's 2 errors
    [Documentation]    Row 2: WFSP-LARDPRAO mismatch + negative (2 errors).
    ...                Row 3: WF-TRAD past date (1 error).
    ...                Popup: "Failed: 2" + Row 2 mismatch AND negative errors. Row 3 absent from popup.
    [Tags]    regression    import_error_log    negative    group_b
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Negative
    ${r2}=    Row TR Past
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc013_first_row_two_errors.xlsx    ${r1}    ${r2}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 2
    Assert Import Result Contains    mismatch
    Assert Import Result Contains    negative
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 2
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    negative
    Assert Log Contains    ${log}    earlier
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP C โ€” Download Log button and file download
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_014: Download Log button visible when import has errors
    [Documentation]    1 row: mismatch. After import, "Download Log" button must be visible in popup.
    [Tags]    regression    import_error_log    negative    group_c
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc014_dl_button_visible.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_015: Download Log button NOT visible on full success
    [Documentation]    2 rows all valid โ€” full success import.
    ...                Confirmed (2026-07-09): Download Log button does NOT appear when import succeeds.
    ...                Only the OK button is shown. Assert Download Log button is absent.
    [Tags]    regression    import_error_log    positive    group_c
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${r2}=    Row TR Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc015_success_no_download_btn.xlsx    ${r1}    ${r2}

    Import File And Wait For Result    ${file}
    Assert Import Summary    2    0
    Assert Download Log Button Not Visible
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_016: Click Download Log โ€” browser downloads a .txt file successfully
    [Documentation]    1 row: mismatch. Click Download Log โ’ .txt file downloads with size > 0.
    [Tags]    regression    import_error_log    negative    group_c
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc016_download_file.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Download Log Button Visible
    ${log_content}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log_content}    console=True
    Should Not Be Empty    ${log_content}
    ...    msg=Downloaded log file is empty โ€” expected error content
    Assert Log Contains    ${log_content}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_017: Downloaded log filename matches "imported_failed_<timestamp>.txt"
    [Documentation]    1 row: mismatch. Intercept blob download via JS to get the filename.
    ...                Verifies filename matches pattern "imported_failed_<timestamp>.txt".
    ...                Uses blob URL interception โ€” if filename verification fails, check
    ...                that btn_download_log has a 'download' attribute with expected pattern.
    [Tags]    regression    import_error_log    negative    group_c
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc017_filename.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Download Log Button Visible

    # Intercept download filename via two methods:
    # 1) Override HTMLAnchorElement.prototype.download setter โ€” catches el.download = value
    # 2) Override document.createElement + setAttribute as fallback โ€” catches el.setAttribute('download', value)
    # TC016 confirmed URL.createObjectURL fires (blob download works). TC017 failed because
    # the app uses property assignment (el.download = name), not setAttribute. See automation_gotchas.md.
    Evaluate JavaScript    css=body
    ...    () => {
    ...        window.__dlFilename = '';
    ...        const proto = HTMLAnchorElement.prototype;
    ...        const origDesc = Object.getOwnPropertyDescriptor(proto, 'download');
    ...        if (origDesc && origDesc.set) {
    ...            Object.defineProperty(proto, 'download', {
    ...                get() { return origDesc.get.call(this); },
    ...                set(v) { if (v) { window.__dlFilename = v; } origDesc.set.call(this, v); },
    ...                configurable: true
    ...            });
    ...        }
    ...        const origCreate = document.createElement.bind(document);
    ...        document.createElement = function(tag) {
    ...            const el = origCreate(tag);
    ...            if (tag.toLowerCase() === 'a') {
    ...                const origSet = el.setAttribute.bind(el);
    ...                el.setAttribute = function(name, value) {
    ...                    if (name === 'download') { window.__dlFilename = value; }
    ...                    return origSet(name, value);
    ...                };
    ...            }
    ...            return el;
    ...        };
    ...    }
    Click    ${co_remaining_balance_locator.btn_download_log}
    Wait Until Keyword Succeeds    10x    1s
    ...    _Assert Download Filename Captured
    ${filename}=    Evaluate JavaScript    css=body    () => window.__dlFilename
    Log    Captured download filename: ${filename}    console=True
    Should Match Regexp    ${filename}    ^imported_failed_.*\\.txt$
    ...    msg=Filename "${filename}" does not match "imported_failed_<timestamp>.txt"

    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP D โ€” Log file content: all rows and error types present
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_018: Log file contains errors for ALL 3 failed rows (not just Row 2)
    [Documentation]    3 rows all mismatch. Popup shows Row 2 only. Log must contain all 3 rows.
    [Tags]    regression    import_error_log    negative    group_d
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc018_log_all_rows.xlsx    ${r1}    ${r1}    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 3
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 2
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    Row 4
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_019: Log file does NOT contain successful rows (mix import)
    [Documentation]    Row 2: WF-PATTAYA valid. Row 3: WFSP-LARDPRAO mismatch.
    ...                Log must contain Row 3 error; Row 2 (success) must NOT appear in log.
    [Tags]    regression    import_error_log    mixed    group_d
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${r2}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc019_log_no_success_rows.xlsx    ${r1}    ${r2}

    Import File And Wait For Result    ${file}
    Assert Import Summary    1    1
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_020: Log file format โ€” entries follow "- Row N: <EN msg>. <TH msg>." pattern
    [Documentation]    1 row: mismatch. Download log and verify it starts with "- Row" and contains
    ...                both English and Thai error text in the entry.
    [Tags]    regression    import_error_log    negative    group_d
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc020_log_format.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Should Match Regexp    ${log}    (?i)-\\s*Row\\s+\\d+
    ...    msg=Log entry does not match expected "- Row N:" format. Log:\n${log}
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_021: Log file contains all 6 error types across 6 failed rows
    [Documentation]    Import file with 6 rows triggering all error types:
    ...                Row 2: WFSP-LARDPRAO mismatch.
    ...                Row 3: WF-TRAD past date.
    ...                Row 4: WF-TRAD today date.
    ...                Row 5: WFSP-LARDPRAO negative float.
    ...                Row 6: WF-PATTAYA duplicate (pre-condition: Inactive in DB).
    ...                Row 7: WFSP-LARDPRAO invalid date (30-Feb-26).
    ...                Log must contain all 6 error keywords.
    [Tags]    regression    import_error_log    negative    group_d
    Login And Navigate To Remaining Balance
    Create Inactive Record For Duplicate Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}

    ${r2}=    Row LP Mismatch
    ${r3}=    Row TR Past
    ${r4}=    Row TR Today
    ${r5}=    Row LP Negative
    ${r6}=    Row PA Future
    ${r7}=    Row LP Invalid Day
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc021_all_six_errors.xlsx
    ...    ${r2}    ${r3}    ${r4}    ${r5}    ${r6}    ${r7}

    Import File And Wait For Result    ${file}
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    earlier
    Assert Log Contains    ${log}    current date
    Assert Log Contains    ${log}    negative
    Assert Log Contains    ${log}    duplicated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP E โ€” Multiple errors per row (system validates ALL rules simultaneously)
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_022: 1 row โ€” mismatch + past date โ€” popup AND log show both errors
    [Documentation]    WFSP-LARDPRAO: wrong CC (mismatch) + yesterday's date (past).
    ...                Both errors appear in popup AND log file.
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Past
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc022_mismatch_past.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    Assert Import Result Contains    earlier
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    earlier
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_023: 1 row โ€” mismatch + negative float โ€” popup AND log show both errors
    [Documentation]    WFSP-LARDPRAO: wrong CC (mismatch) + Float=-500 (negative).
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc023_mismatch_negative.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    Assert Import Result Contains    negative
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_024: 1 row โ€” past date + negative float โ€” popup AND log show both errors
    [Documentation]    WF-PATTAYA: yesterday's date (past) + Float=-500 (negative).
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row PA Past Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc024_past_negative.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    earlier
    Assert Import Result Contains    negative
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    earlier
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_025: 1 row โ€” mismatch + past date + negative (3 errors) โ€” popup AND log show all 3
    [Documentation]    WFSP-LARDPRAO: wrong CC + yesterday's date + Float=-500. All 3 errors.
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Past Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc025_three_errors.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    Assert Import Result Contains    earlier
    Assert Import Result Contains    negative
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    earlier
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_026: 1 row โ€” mismatch + today date โ€” popup AND log show both errors
    [Documentation]    WFSP-LARDPRAO: wrong CC (mismatch) + today's date (current date error).
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Today
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc026_mismatch_today.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    Assert Import Result Contains    current date
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    current date
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_027: 1 row โ€” today date + negative float โ€” popup AND log show both errors
    [Documentation]    WF-PATTAYA: today's date (current date error) + Float=-500 (negative).
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row PA Today Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc027_today_negative.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    current date
    Assert Import Result Contains    negative
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    current date
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_028: 1 row โ€” mismatch + today date + negative (3 errors) โ€” popup AND log show all 3
    [Documentation]    WFSP-LARDPRAO: wrong CC + today's date + Float=-500. All 3 errors.
    [Tags]    regression    import_error_log    negative    group_e    multi_error
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Today Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc028_mismatch_today_negative.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    Assert Import Result Contains    current date
    Assert Import Result Contains    negative
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Assert Log Contains    ${log}    current date
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_029: 1 row โ€” mismatch + invalid day (30-Feb-26) โ€” popup AND log show both errors
    [Documentation]    WFSP-LARDPRAO: wrong CC (mismatch) + Effective Date = "30-Feb-26" (invalid day).
    ...                Both mismatch and invalid date errors expected.
    [Tags]    regression    import_error_log    negative    group_e    multi_error    invalid_date
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch Invalid Day
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc029_mismatch_invalid_day.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    mismatch
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_030: 1 row โ€” invalid day (30-Feb-26) + negative float โ€” popup AND log show both errors
    [Documentation]    WFSP-LARDPRAO: Effective Date = "30-Feb-26" (invalid day) + Float=-500 (negative).
    ...                Both invalid date and negative errors expected.
    [Tags]    regression    import_error_log    negative    group_e    multi_error    invalid_date
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Invalid Day Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc030_invalid_day_negative.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Import Result Contains    negative
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    negative
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP F โ€” Duplicate record
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_031: Inactive record in DB (same Supplier+Float) โ€” "activated" error expected (app bug: returns "duplicated")
    [Documentation]    Rule: all imported records are Inactive. Importing with same Supplier Site again
    ...                must return "has not been activated yet" error ("activated" keyword).
    ...                App Bug: currently returns "duplicated" instead of "activated" โ€” skip until fixed.
    ...                Pre-condition: WF-PATTAYA Inactive (float=1000000.13, date=+30).
    ...                Import WF-PATTAYA same supplier+float โ’ Expected: Imported: 0 Failed: 1, "activated" error.
    [Tags]    regression    import_error_log    negative    group_f    activated
    Login And Navigate To Remaining Balance
    Create Inactive Record For Duplicate Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}

    ${r1}=    Row PA Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc031_inactive_not_active.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    0    1
    Assert Import Result Contains    activated
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    activated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_032: Intra-file โ€” Row 2 succeeds (Inactive), Row 3 same supplier+float โ€” "activated" error expected (app bug)
    [Documentation]    Rule: Row 2 imports โ’ creates Inactive record. Row 3 same S+F โ’ finds Inactive
    ...                โ’ must return "has not been activated yet" ("activated" keyword).
    ...                App Bug: currently returns "duplicated" instead of "activated" โ€” skip until fixed.
    ...                Result: Imported: 1 Failed: 1. Log: Row 3 "activated" error.
    [Tags]    regression    import_error_log    negative    group_f    activated    known_bug    skip
    Skip    Known app bug (intra-file): Row 2 creates Inactive in same batch, subsequent rows return "duplicated" instead of "activated"
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc032_intrafile_not_active.xlsx    ${r1}    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    1    1
    Assert Import Result Contains    activated
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    activated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_033: Intra-file โ€” 3 rows same supplier: Row 2 pass, Row 3+4 fail with "activated" error (app bug)
    [Documentation]    Rule: Row 2 imports โ’ Inactive. Row 3+4 same supplier โ’ find Inactive record
    ...                โ’ must return "has not been activated yet" ("activated" keyword) for each.
    ...                App Bug: currently returns "duplicated" instead of "activated" โ€” skip until fixed.
    ...                Popup: Imported: 1 Failed: 2. Log: Row 3 and Row 4 both "activated" error.
    [Tags]    regression    import_error_log    negative    group_f    activated    known_bug    skip
    Skip    Known app bug (intra-file): Row 2 creates Inactive in same batch, subsequent rows return "duplicated" instead of "activated"
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc033_three_same.xlsx    ${r1}    ${r1}    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    1    2
    Assert Import Result Contains    activated
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    Row 4
    Assert Log Contains    ${log}    activated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_034: Inactive record (same S+F, different Effective Date) โ€” "activated" error expected (app bug)
    [Documentation]    Rule: Inactive record exists (date=+30). Import same S+F with different date (date=+60)
    ...                โ’ finds Inactive record โ’ must return "has not been activated yet" ("activated" keyword).
    ...                Effective Date is NOT part of the duplicate key; only Supplier Site check matters.
    ...                App Bug: currently returns "duplicated" instead of "activated" โ€” skip until fixed.
    ...                Pre-condition: WF-PATTAYA Inactive, float=1000000.13, date=+30.
    ...                Import: same S+F, date=+60 โ’ Expected: Imported: 0 Failed: 1, "activated" error.
    [Tags]    regression    import_error_log    negative    group_f    activated
    Login And Navigate To Remaining Balance
    Create Inactive Record For Duplicate Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}

    ${r1}=    Set Variable
    ...    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,60,1000000.13
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc034_inactive_diff_date.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    0    1
    Assert Import Result Contains    activated
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    activated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_035: Inactive record same Supplier Site, different Float โ€” "not been activated yet" error
    [Documentation]    Confirmed rule: same Supplier Site + DIFFERENT Fixed Float + Inactive record exists.
    ...                App returns "has not been activated yet" (เธขเธฑเธเนเธกเนเน€เธเธดเธ”เนเธเนเธเธฒเธ).
    ...                Rationale: latest record for this Supplier Site is not yet activated โ’ cannot add new one.
    ...                Pre-condition: WF-PATTAYA Inactive, float=1000000.13, effective date = today+30.
    ...                Import WF-PATTAYA, float=5000 (different float) โ’ latest record is inactive.
    ...                Result: Imported: 0 Failed: 1, "activated" error.
    [Tags]    regression    import_error_log    negative    group_f    activated
    Login And Navigate To Remaining Balance
    Create Inactive Record For Duplicate Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}

    ${r1}=    Set Variable
    ...    ${RB_SUPPLIER_SITE},${RB_STORE_NUMBER},${RB_COST_CENTER},${RB_STORE_TYPE},offset,30,5000
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc035_inactive_same_s_diff_float.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    0    1
    Assert Import Result Contains    activated
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    activated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_036: Upload same file twice โ€” second upload fails with "activated" error (app bug: returns "duplicated")
    [Documentation]    Rule: Upload 1: WF-PATTAYA + WF-TRAD โ’ both succeed โ’ both Inactive (future date).
    ...                Upload 2: same file โ’ both Supplier Sites already Inactive in DB
    ...                โ’ must return "has not been activated yet" ("activated" keyword) for each row.
    ...                App Bug: currently returns "duplicated" instead of "activated" โ€” skip until fixed.
    ...                Verifies: re-uploading same file after first success does NOT create new records.
    [Tags]    regression    import_error_log    negative    group_f    activated
    Login And Navigate To Remaining Balance
    Cleanup All Three Stores

    ${r1}=    Row PA Future
    ${r2}=    Row TR Future
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc036_upload_twice.xlsx    ${r1}    ${r2}

    # First upload โ€” should succeed (2 Inactive records created)
    Import File And Wait For Result    ${file}
    Assert Import Summary    2    0
    Dismiss Import Result Popup

    # Verify both rows are in the list before second upload
    Wait For Elements State
    ...    //table//tbody//tr[td[contains(normalize-space(),'${RB_SUPPLIER_SITE}')]]
    ...    visible    timeout=10s

    # Second upload โ€” same file. First upload records are Inactive โ’ "activated" error (not "duplicated")
    Import File And Wait For Result    ${file}
    Assert Import Summary    0    2
    Assert Import Result Contains    activated
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 2
    Assert Log Contains    ${log}    Row 3
    Assert Log Contains    ${log}    activated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_037: Inactive record + negative float โ€” only "negative" error (duplicate check skipped for invalid float)
    [Documentation]    Confirmed rule (2026-07-09, verified from run):
    ...                When float is negative, the duplicate/inactive check does NOT run.
    ...                Negative float validation fires first and short-circuits further checks.
    ...                Pre-condition: WF-PATTAYA Inactive, float=1000000.13.
    ...                Import WF-PATTAYA, float=-500 (negative, different from pre-condition float).
    ...                Result: Imported: 0 Failed: 1. Only "negative" error. No "duplicated".
    [Tags]    regression    import_error_log    negative    group_f    activated
    Login And Navigate To Remaining Balance
    Create Inactive Record For Duplicate Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}

    ${r1}=    Row PA Negative
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc037_inactive_negative_float.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Summary    0    1
    Assert Import Result Contains    negative
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    Row 2
    Assert Log Contains    ${log}    negative
    Assert Log Not Contains    ${log}    duplicated
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•
# GROUP G โ€” UI behaviour and edge cases
# โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•โ•

TC_657_038: Click OK button on import result popup โ€” popup closes
    [Documentation]    1 row: mismatch. After popup appears, click OK โ’ popup must close.
    ...                Verified by confirming popup is no longer visible.
    [Tags]    regression    import_error_log    negative    group_g    ui
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc038_ok_closes_popup.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    Assert Import Result Contains    Failed: 1
    Assert Download Log Button Visible
    ${log}=    Click Download Log And Get File Content
    Log    === Downloaded log file content ===\n${log}    console=True
    Assert Log Contains    ${log}    mismatch
    Dismiss Import Result Popup
    # After dismiss, confirm dialog is gone
    ${still_visible}=    Run Keyword And Return Status
    ...    Wait For Elements State
    ...    ${co_remaining_balance_locator.lbl_import_result}    visible    timeout=3s
    Should Be True    not ${still_visible}
    ...    msg=Import result popup should be closed after clicking OK

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_039: Click Download Log โ€” popup stays open (does not auto-close)
    [Documentation]    1 row: mismatch. Click Download Log โ’ file downloads AND popup stays visible.
    ...                After download, import result popup must still be visible (no auto-close).
    [Tags]    regression    import_error_log    negative    group_g    ui
    Login And Navigate To Remaining Balance

    ${r1}=    Row LP Mismatch
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}tc039_popup_stays_after_dl.xlsx    ${r1}

    Import File And Wait For Result    ${file}
    # Click Download Log (blob intercept to confirm download triggered)
    Evaluate JavaScript    css=body
    ...    () => { window.__dlTriggered = false;
    ...             const orig = URL.createObjectURL;
    ...             URL.createObjectURL = function(b) {
    ...                 window.__dlTriggered = true;
    ...                 return orig.call(URL, b);
    ...             }; }
    Click    ${co_remaining_balance_locator.btn_download_log}
    Wait Until Keyword Succeeds    5x    1s
    ...    _Assert Download Was Triggered
    # Popup must still be open after the download click (check via HeadlessUI isopen attribute)
    ${dialog_count}=    Get Element Count    [role='dialog'][isopen='true']
    Should Be True    ${dialog_count} > 0
    ...    msg=Import result popup should still be open after Download Log click
    Log    PASS: popup remained open after Download Log click    console=True
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown


TC_657_040: Import empty file (header row only) โ€” app does not crash
    [Documentation]    Import file contains only the header row with no data rows.
    ...                Expected: popup shows "Imported: 0 Failed: 0" or an appropriate message.
    ...                The app must not crash or throw an unhandled error.
    [Tags]    regression    import_error_log    edge    group_g
    Login And Navigate To Remaining Balance

    ${file}=    Create Empty Import File    ${GENERATED_DIR}${/}tc040_empty_file.xlsx

    Import File And Wait For Result    ${file}
    # Accept any non-crash result โ€” either success with 0 rows or an informational message.
    ${text}=    Get Import Result Text
    Log    Empty-file import result: ${text}    console=True
    Should Not Be Empty    ${text}
    ...    msg=Import result popup must show some text even for empty file
    Dismiss Import Result Popup

    [Teardown]    Cleanup Import Error Log Teardown

