*** Settings ***
Documentation    Regression: Remaining Balance Edit and Delete conditions (FINP2P-655 + FINP2P-611).
...
...              FINP2P-655: Edit/Delete master remaining balance — R10_030–038 (7 cases, all Passed)
...              FINP2P-611: Disable edit fixed float — R10_024–029 (6 cases, all Not start)
...              Note: FINP2P-611 confirmed duplicate scope of FINP2P-655 (dev comment 2026-06-23).
...
...              TC_RB_EDIT_001 — Negative fixed float rejected on edit           (FINP2P-655 R10_030)
...              TC_RB_EDIT_002 — Past effective date rejected on edit             (FINP2P-611 R10_027)
...              TC_RB_EDIT_003 — Today effective date rejected on edit            (FINP2P-611 R10_028)
...              TC_RB_EDIT_004 — Valid fixed float accepted on edit               (FINP2P-655 R10_032 / FINP2P-611 R10_026)
...              TC_RB_EDIT_005 — Future effective date accepted on edit           (FINP2P-611 R10_029)
...              TC_RB_DEL_001  — Multiple rows selected for delete is rejected   (FINP2P-655 R10_038)
...
...              Pre-condition for all edit tests: WF-PATTAYA / 5004 / 10054 / HYPERMARKET Inactive record.
...              Each test creates its own record and cleans up in teardown.
...
...              Skipped (not automated):
...                R10_024/025: requires Active / previously-used record (live data dependency)
...                R10_033: rounding behavior (complex UI verification)
...                R10_034: multi-row edit error (requires Active data)
...                R10_035: cancel/X button (low regression value)

Library     ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource    ../../resources/settings/master_data_settings.resource
Resource    ../../resources/keywords/login_keywords.resource
Resource    ../../resources/keywords/pages/master_data/co_remaining_balance_page.resource
Variables   ../../resources/variables/test_data.yaml
Library     DateTime
Library     String


*** Test Cases ***
TC_RB_EDIT_001: Edit Negative Fixed Float Is Rejected
    [Documentation]    FINP2P-655 R10_030.
    ...                Pre-condition: create WF-PATTAYA Inactive record (future date).
    ...                Open edit form → set Fixed Float to negative value → Save.
    ...                Expected error (confirmed from FINP2P-655):
    ...                "Supplier site XXX can't edit a fixed float that is a negative amount."
    ...                Assertion: contains "negative".
    [Tags]    regression    master_data    remaining_balance    edit    validation    negative
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List
    Create Record For Edit Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}    ${RB_FIXED_FLOAT}
    Open Edit Form For Row    ${RB_SUPPLIER_SITE}
    Enter Fixed Float    ${RB_NEGATIVE_FLOAT}
    Submit Edit Form Save Only
    Assert Validation Error And Dismiss    negative
    Cancel And Close Form
    [Teardown]    Cleanup Remaining Balance Teardown    ${RB_SUPPLIER_SITE}


TC_RB_EDIT_002: Edit Past Effective Date Is Rejected
    [Documentation]    FINP2P-611 R10_027.
    ...                Pre-condition: create WF-PATTAYA Inactive record (future date).
    ...                Open edit form → change Effective Date to yesterday → Save.
    ...                Expected error (confirmed from FINP2P-655):
    ...                "Supplier site XXX can't edit the effective date earlier than the current date."
    ...                Assertion: contains "earlier".
    [Tags]    regression    master_data    remaining_balance    edit    validation    negative
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List
    Create Record For Edit Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}    ${RB_FIXED_FLOAT}
    Open Edit Form For Row    ${RB_SUPPLIER_SITE}
    ${past}=    Get Past Date String
    Log    Changing effective date to past: ${past}    console=True
    Enter Effective Date    ${past}
    Submit Edit Form Save Only
    Assert Validation Error And Dismiss    earlier
    Cancel And Close Form
    [Teardown]    Cleanup Remaining Balance Teardown    ${RB_SUPPLIER_SITE}


TC_RB_EDIT_003: Edit Today Effective Date Is Rejected
    [Documentation]    FINP2P-611 R10_028.
    ...                Pre-condition: create WF-PATTAYA Inactive record (future date).
    ...                Open edit form → change Effective Date to today → Save.
    ...                Expected error (confirmed from FINP2P-655):
    ...                "Supplier site XXX is enabled the effective date to the current date."
    ...                Assertion: contains "current date".
    [Tags]    regression    master_data    remaining_balance    edit    validation    negative
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List
    Create Record For Edit Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}    ${RB_FIXED_FLOAT}
    Open Edit Form For Row    ${RB_SUPPLIER_SITE}
    ${today}=    Get Today Date String
    Log    Changing effective date to today: ${today}    console=True
    Enter Effective Date    ${today}
    Submit Edit Form Save Only
    Assert Validation Error And Dismiss    current date
    Cancel And Close Form
    [Teardown]    Cleanup Remaining Balance Teardown    ${RB_SUPPLIER_SITE}


TC_RB_EDIT_004: Edit Inactive Record Valid Fixed Float Succeeds
    [Documentation]    FINP2P-655 R10_032 / FINP2P-611 R10_026.
    ...                Pre-condition: create WF-PATTAYA Inactive record (fixed float = ${RB_FIXED_FLOAT}).
    ...                Open edit form → change Fixed Float to 500.00 → Save.
    ...                Expected: record updated successfully — row still visible in list.
    [Tags]    regression    master_data    remaining_balance    edit    positive
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List
    Create Record For Edit Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}    ${RB_FIXED_FLOAT}
    Open Edit Form For Row    ${RB_SUPPLIER_SITE}
    Enter Fixed Float    500.00
    Log    Saving edit with valid fixed float = 500.00    console=True
    Submit Edit Form
    Wait For Elements State
    ...    //table//tbody//tr[td[contains(normalize-space(),'${RB_SUPPLIER_SITE}')]]
    ...    visible    timeout=10s
    Log    PASS: ${RB_SUPPLIER_SITE} row visible after edit    console=True
    Take Screenshot
    [Teardown]    Cleanup Remaining Balance Teardown    ${RB_SUPPLIER_SITE}


TC_RB_EDIT_005: Edit Inactive Record Future Date Succeeds
    [Documentation]    FINP2P-611 R10_029.
    ...                Pre-condition: create WF-PATTAYA Inactive record (effective date = today+30).
    ...                Open edit form → change Effective Date to today+60 → Save.
    ...                Expected: record updated successfully — row still visible in list.
    [Tags]    regression    master_data    remaining_balance    edit    positive
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List
    Create Record For Edit Test
    ...    ${RB_SUPPLIER_SITE}    ${RB_STORE_NUMBER}    ${RB_COST_CENTER}    ${RB_STORE_TYPE}    ${RB_FIXED_FLOAT}
    Open Edit Form For Row    ${RB_SUPPLIER_SITE}
    ${far_future}=    Get Far Future Date String
    Log    Changing effective date to far future: ${far_future}    console=True
    Enter Effective Date    ${far_future}
    Submit Edit Form
    Wait For Elements State
    ...    //table//tbody//tr[td[contains(normalize-space(),'${RB_SUPPLIER_SITE}')]]
    ...    visible    timeout=10s
    Log    PASS: ${RB_SUPPLIER_SITE} row visible after date edit    console=True
    Take Screenshot
    [Teardown]    Cleanup Remaining Balance Teardown    ${RB_SUPPLIER_SITE}


TC_RB_DEL_001: Delete Multiple Records Is Rejected
    [Documentation]    FINP2P-655 R10_038.
    ...                Select 2 rows from the Remaining Balance list and click Delete.
    ...                Expected error (from FINP2P-655): "Unable to complete the transaction, please select one."
    ...                App displays: "Unable to complete the transaction." followed by Thai-language suffix.
    ...                Assertion: contains "Unable to complete" (English prefix confirmed present in live app).
    ...                Row selection: click row 1, then Ctrl+click row 2 (no checkbox in DOM).
    ...
    ...                Pre-condition: at least 2 rows must be visible in the list.
    [Tags]    regression    master_data    remaining_balance    delete    validation    negative
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Navigate To Remaining Balance List
    Wait For Elements State    //table//tbody//tr[2]    visible    timeout=10s
    Log    Selecting 2 rows for multiple-delete test (row click + Ctrl+click)    console=True
    Click    //table//tbody//tr[1]
    Sleep    0.3s
    Keyboard Key    down    Control
    Click    //table//tbody//tr[2]
    Keyboard Key    up    Control
    Sleep    0.3s
    Take Screenshot
    Click    ${co_remaining_balance_locator.btn_delete}
    Sleep    2s
    Assert Validation Error And Dismiss    Unable to complete
    [Teardown]    Default test teardown
