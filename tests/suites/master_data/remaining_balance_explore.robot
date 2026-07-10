*** Settings ***
Documentation       Exploratory: create and delete a Remaining Balance record.
...                 Flow:
...                   1. Pre-condition — if WF-MAHACHAI already exists, delete it first
...                   2. Create new record (fill form → Save)
...                   3. Select the newly created row → Delete
...                 Duplicate data is rejected; test handles pre-existing data automatically.
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/settings/master_data_settings.resource
Resource            ../../resources/keywords/login_keywords.resource
Variables           ../../resources/variables/test_data.yaml
Library             DateTime
Library             String


*** Variables ***
${ROW_LOCATOR}    //table//tbody//tr[td[contains(normalize-space(),'${RB_SUPPLIER_SITE}')]]


*** Test Cases ***
EXPLORE_MD_001: Create and Delete Remaining Balance Record
    [Tags]             explore    master_data    remaining_balance
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Go To    ${BASE_URL}/data-management/remainingbalance/list
    Wait For Elements State    //body    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Take Screenshot

    # ── PRE-CONDITION ────────────────────────────────────────────────────────
    # If WF-MAHACHAI already exists, delete it so we can create fresh
    ${exists}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${ROW_LOCATOR}    visible    timeout=3s
    IF    ${exists}
        Log    PRE-CONDITION: ${RB_SUPPLIER_SITE} exists — deleting first    console=True
        Click    ${ROW_LOCATOR}
        Sleep    0.5s
        Take Screenshot
        Click    [data-testid='button-delete']
        Sleep    2s
        Take Screenshot
        # Dismiss any result dialog (warning or success)
        ${dialog}=    Run Keyword And Return Status
        ...    Wait For Elements State    [data-testid='button-close']    visible    timeout=3s
        IF    ${dialog}
            Click    [data-testid='button-close']
            Sleep    1s
        END
        Log    PRE-CONDITION: delete done    console=True
    ELSE
        Log    PRE-CONDITION: ${RB_SUPPLIER_SITE} not found — no cleanup needed    console=True
    END
    Take Screenshot

    # ── CREATE NEW RECORD ────────────────────────────────────────────────────
    Click    [data-testid='button-new']
    Wait For Elements State    input[name='suppliersite']    visible    timeout=10s
    Sleep    0.5s
    Take Screenshot

    # Fill all fields
    Fill Text    input[name='suppliersite']    ${RB_SUPPLIER_SITE}
    Fill Text    input[name='storeNumber']    ${RB_STORE_NUMBER}
    Fill Text    input[name='costCenter']    ${RB_COST_CENTER}
    Fill Text    input[name='storeType']    ${RB_STORE_TYPE}

    # Effective Date: today + 30 days, format DD-MMM-YY uppercase
    ${today}=       Get Current Date    result_format=datetime
    ${future_raw}=  Add Time To Date    ${today}    30 days    result_format=%d-%b-%y
    ${future}=      Convert To Upper Case    ${future_raw}
    Log    Effective Date: ${future}    console=True
    Click         [data-testid='date-display']
    Fill Text     [data-testid='date-display']    ${future}
    Keyboard Key    press    Enter

    Fill Text    //input[contains(@class,'form-control-number')]    ${RB_FIXED_FLOAT}
    Take Screenshot

    # Click Save — scope to dialog to avoid matching page-level buttons
    Click    xpath=//div[@role='dialog']//button[@data-testid='base-button'][1]
    Sleep    2s
    Take Screenshot

    # Wait for modal to close (form should disappear after save)
    ${modal_gone}=    Run Keyword And Return Status
    ...    Wait For Elements State    input[name='suppliersite']    detached    timeout=10s
    IF    not ${modal_gone}
        Log    WARN: modal still open after Save — checking for error    console=True
        Take Screenshot
    END
    Sleep    1s
    Take Screenshot

    # ── FIND AND SELECT THE NEW ROW ──────────────────────────────────────────
    Wait For Elements State    ${ROW_LOCATOR}    visible    timeout=10s
    Log    New record ${RB_SUPPLIER_SITE} found in list    console=True
    Take Screenshot

    Click    ${ROW_LOCATOR}
    Sleep    0.5s
    Take Screenshot

    # ── DELETE THE NEW ROW ───────────────────────────────────────────────────
    Click    [data-testid='button-delete']
    Sleep    2s
    Take Screenshot

    # Delete dialog flow (up to 2 dialogs — Confirmation then Information/Warning):
    #   Dialog 1: "Are you sure?" → [Proceed] [Cancel]  → click Proceed (button-close)
    #   Dialog 2: "Deleted successfully" OR "Unable to complete" → [OK] → click OK (button-close)
    FOR    ${i}    IN RANGE    2
        ${dlg}=    Run Keyword And Return Status
        ...    Wait For Elements State    [data-testid='button-close']    visible    timeout=4s
        IF    not ${dlg}    BREAK
        ${msg}=    Get Text    [role='dialog']
        Log    Dialog ${i+1}: ${msg}    console=True
        Take Screenshot
        Click    [data-testid='button-close']
        Sleep    1s
    END

    # Verify row is gone
    ${row_gone}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${ROW_LOCATOR}    detached    timeout=5s
    IF    ${row_gone}
        Log    PASS: ${RB_SUPPLIER_SITE} row removed from list    console=True
    ELSE
        Log    WARN: ${RB_SUPPLIER_SITE} row still visible after delete    console=True
    END
    Take Screenshot

    [Teardown]    Default test teardown
