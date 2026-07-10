*** Settings ***
Library    Browser
Library    DateTime
Library    String
Resource   ../../common/cpwebcommon.resource
Variables  ../../../locators/master_data/co_remaining_balance_locators.yaml


*** Keywords ***
Verify Remaining Balance Page Loaded
    Wait For Elements State    //body    visible    timeout=${PAGE_LOAD_TIMEOUT}
    ${url}=    Get Url
    Should Contain    ${url}    data-management/remainingbalance
    Log    Remaining Balance page URL: ${url}    console=True
    Take Screenshot    filename=EMBED

Click New Button
    Click element when ready    ${co_remaining_balance_locator.btn_new}

Enter Supplier Site
    [Arguments]    ${value}
    Fill Text    ${co_remaining_balance_locator.drp_supplier_site}    ${value}

Enter Store Number
    [Arguments]    ${value}
    Fill Text    ${co_remaining_balance_locator.drp_store_number}    ${value}

Enter Cost Center
    [Arguments]    ${value}
    Fill Text    ${co_remaining_balance_locator.drp_cost_center}    ${value}

Enter Store Type
    [Arguments]    ${value}
    Fill Text    ${co_remaining_balance_locator.drp_store_type}    ${value}

Enter Effective Date Future
    # Calculates today + 30 days; format: DD-MMM-YY uppercase (e.g. 19-JUL-26)
    # v-calendar date-display input accepts typed text directly.
    ${today}=       Get Current Date    result_format=datetime
    ${future_raw}=  Add Time To Date    ${today}    30 days    result_format=%d-%b-%y
    ${future}=      Convert To Upper Case    ${future_raw}
    Log    Effective Date (future): ${future}    console=True
    Click         ${co_remaining_balance_locator.inp_effective_date}
    Fill Text     ${co_remaining_balance_locator.inp_effective_date}    ${future}
    Keyboard Key    press    Enter

Enter Fixed Float
    [Arguments]    ${amount}
    Fill Text    ${co_remaining_balance_locator.inp_fixed_float}    ${amount}

Fill Remaining Balance Form
    [Arguments]    ${supplier_site}    ${store_number}    ${cost_center}    ${store_type}    ${fixed_float}
    Wait For Elements State    ${co_remaining_balance_locator.drp_supplier_site}    visible    timeout=10s
    Enter Supplier Site     ${supplier_site}
    Enter Store Number      ${store_number}
    Enter Cost Center       ${cost_center}
    Enter Store Type        ${store_type}
    Enter Effective Date Future
    Enter Fixed Float       ${fixed_float}
    Take Screenshot    filename=EMBED

Submit Remaining Balance Form
    # btn_save is scoped to dialog to avoid strict-mode error from page-level buttons
    Click element when ready    ${co_remaining_balance_locator.btn_save}
    Sleep    2s
    # Handle two dialogs: Confirmation (Proceed) then Information (OK)
    FOR    ${i}    IN RANGE    2
        ${dlg}=    Run Keyword And Return Status
        ...    Wait For Elements State
        ...    ${co_remaining_balance_locator.btn_dialog_action}    visible    timeout=4s
        IF    not ${dlg}    BREAK
        Click    ${co_remaining_balance_locator.btn_dialog_action}
        Sleep    1s
    END
    Take Screenshot    filename=EMBED

Submit Remaining Balance Form Save Only
    # Click Save without auto-dismissing dialogs — caller is responsible for assertion + dismiss
    Click element when ready    ${co_remaining_balance_locator.btn_save}
    Sleep    2s

Navigate To Remaining Balance List
    Go To    ${BASE_URL}/data-management/remainingbalance/list
    Wait For Elements State    //body    visible    timeout=${PAGE_LOAD_TIMEOUT}

Get Future Date String
    # Returns today + 30 days in DD-MMM-YY uppercase format (e.g. "23-JUL-26")
    ${today}=        Get Current Date    result_format=datetime
    ${future_raw}=   Add Time To Date    ${today}    30 days    result_format=%d-%b-%y
    ${date}=         Convert To Upper Case    ${future_raw}
    RETURN    ${date}

Get Past Date String
    # Returns yesterday in DD-MMM-YY uppercase format — used to test past-date rejection
    ${today}=      Get Current Date    result_format=datetime
    ${past_raw}=   Add Time To Date    ${today}    -1 days    result_format=%d-%b-%y
    ${date}=       Convert To Upper Case    ${past_raw}
    RETURN    ${date}

Get Today Date String
    # Returns today in DD-MMM-YY uppercase format — used to test current-date rejection
    ${date_raw}=   Get Current Date    result_format=%d-%b-%y
    ${date}=       Convert To Upper Case    ${date_raw}
    RETURN    ${date}

Get Wrong Format Date String
    # Returns a string that cannot be parsed as any valid date by the backend.
    # Previous approach (DD/MM/YYYY e.g. "24/07/2026") was auto-converted by backend — rejected as test data.
    # Current approach: year far out of range (277777) — no date parser can accept this.
    # Used by TC_RB_IMP_VAL_008 (Import path only — Add path is blocked by UI date picker).
    ${today}=      Get Current Date    result_format=datetime
    ${day_month}=  Add Time To Date    ${today}    30 days    result_format=%d/%m
    RETURN    ${day_month}/277777

Enter Effective Date
    [Arguments]    ${date_string}
    # date_string must be DD-MMM-YY uppercase (e.g. "23-JUL-26")
    Click         ${co_remaining_balance_locator.inp_effective_date}
    Fill Text     ${co_remaining_balance_locator.inp_effective_date}    ${date_string}
    Keyboard Key    press    Enter

Fill Remaining Balance Form With Date
    [Arguments]    ${supplier_site}    ${store_number}    ${cost_center}    ${store_type}    ${date_string}    ${fixed_float}
    Wait For Elements State    ${co_remaining_balance_locator.drp_supplier_site}    visible    timeout=10s
    Enter Supplier Site     ${supplier_site}
    Enter Store Number      ${store_number}
    Enter Cost Center       ${cost_center}
    Enter Store Type        ${store_type}
    Enter Effective Date    ${date_string}
    Enter Fixed Float       ${fixed_float}
    Take Screenshot    filename=EMBED

Assert Validation Error And Dismiss
    [Arguments]    ${expected_text}
    # Wait for the error/warning dialog's dismiss button.
    # Form modal uses button-close-modal (X); validation overlays use button-close (OK/Proceed).
    Wait For Elements State    [data-testid='button-close']    visible    timeout=8s
    Sleep    0.3s
    # Target the dialog that CONTAINS button-close — Playwright :has() filters to only
    # that dialog, avoiding strict-mode when the form dialog is also open simultaneously.
    ${dialog_text}=    Get Text    css=[role='dialog']:has([data-testid='button-close'])
    Log    Validation dialog text: ${dialog_text}    console=True
    Take Screenshot    filename=EMBED
    Should Contain    ${dialog_text}    ${expected_text}    ignore_case=True
    ...    msg=Expected "${expected_text}" but dialog text was: ${dialog_text}
    Click    [data-testid='button-close']
    Sleep    0.5s

Cancel And Close Form
    # Safely closes the New/Edit modal if still open
    ${form_open}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${co_remaining_balance_locator.btn_cancel}    visible    timeout=3s
    IF    ${form_open}
        Click    ${co_remaining_balance_locator.btn_cancel}
        Sleep    0.5s
    END

Delete Remaining Balance Row If Exists
    [Arguments]    ${supplier_site}
    ${row_loc}=    Set Variable    //table//tbody//tr[td[contains(normalize-space(),'${supplier_site}')]]
    ${exists}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${row_loc}    visible    timeout=3s
    IF    ${exists}
        Click    ${row_loc}
        Sleep    0.5s
        Click    [data-testid='button-delete']
        Sleep    2s
        FOR    ${i}    IN RANGE    2
            ${dlg}=    Run Keyword And Return Status
            ...    Wait For Elements State    ${co_remaining_balance_locator.btn_dialog_action}    visible    timeout=4s
            IF    not ${dlg}    BREAK
            Click    ${co_remaining_balance_locator.btn_dialog_action}
            Sleep    1s
        END
        Log    Deleted existing ${supplier_site} record    console=True
    END

Cleanup Remaining Balance Teardown
    [Arguments]    ${supplier_site}
    Run Keyword And Ignore Error    Navigate To Remaining Balance List
    Run Keyword And Ignore Error    Delete Remaining Balance Row If Exists    ${supplier_site}
    Default test teardown

Get Far Future Date String
    # Returns today + 60 days in DD-MMM-YY uppercase — used in edit-date success tests
    # so the new date is clearly different from the +30 days original creation date.
    ${today}=        Get Current Date    result_format=datetime
    ${future_raw}=   Add Time To Date    ${today}    60 days    result_format=%d-%b-%y
    ${date}=         Convert To Upper Case    ${future_raw}
    RETURN    ${date}

Create Record For Edit Test
    [Arguments]    ${supplier_site}    ${store_number}    ${cost_center}    ${store_type}    ${fixed_float}
    # Deletes any existing record and creates a fresh Inactive one for edit tests.
    # Caller must already be on the Remaining Balance list page.
    Delete Remaining Balance Row If Exists    ${supplier_site}
    ${future}=    Get Future Date String
    Click New Button
    Fill Remaining Balance Form With Date
    ...    ${supplier_site}    ${store_number}    ${cost_center}    ${store_type}    ${future}    ${fixed_float}
    Submit Remaining Balance Form
    Wait For Elements State
    ...    //table//tbody//tr[td[contains(normalize-space(),'${supplier_site}')]]
    ...    visible    timeout=10s
    Log    Pre-condition: ${supplier_site} Inactive record created for edit test    console=True

Open Edit Form For Row
    [Arguments]    ${supplier_site}
    # Clicks the row to select it, then clicks the Edit button that appears.
    ${row_loc}=    Set Variable
    ...    //table//tbody//tr[td[contains(normalize-space(),'${supplier_site}')]]
    Wait For Elements State    ${row_loc}    visible    timeout=5s
    Click    ${row_loc}
    Sleep    0.5s
    Wait For Elements State    ${co_remaining_balance_locator.btn_edit}    visible    timeout=5s
    Click    ${co_remaining_balance_locator.btn_edit}
    Wait For Elements State    ${co_remaining_balance_locator.inp_fixed_float}    visible    timeout=10s
    Log    Edit form opened for: ${supplier_site}    console=True

Click Save In Edit Form
    # JS walk-up from inp_fixed_float to find and click the nearest base-button.
    # Intentionally clicks the button even when CSS-hidden (offsetParent===null) because
    # the form hides Save when input is invalid — JS .click() still fires the Vue handler
    # and triggers server-side validation, which shows the expected error dialog.
    # The offsetParent check is NOT used here by design — see automation_gotchas.md.
    ${result}=    Evaluate JavaScript    css=body
    ...    (() => {
    ...        const input = document.querySelector('[class*="form-control-number"]');
    ...        if (!input) return 'input not found';
    ...        let el = input.parentElement;
    ...        let depth = 0;
    ...        while (el && el.tagName !== 'BODY' && depth < 20) {
    ...            const btn = el.querySelector('button[data-testid="base-button"]');
    ...            if (btn) {
    ...                btn.click();
    ...                return 'clicked depth=' + depth + ' text=' + btn.textContent.trim()
    ...                       + ' visible=' + (btn.offsetParent !== null);
    ...            }
    ...            el = el.parentElement;
    ...            depth++;
    ...        }
    ...        return 'button not found near input';
    ...    })()
    Log    Click Save JS result: ${result}    console=True

Submit Edit Form Save Only
    # For negative edit tests — click Save without auto-dismissing dialogs.
    # Caller is responsible for asserting the validation error and dismissing.
    Click Save In Edit Form
    Sleep    2s

Submit Edit Form
    # For positive edit tests — click Save then auto-dismiss the success dialog.
    Click Save In Edit Form
    Sleep    2s
    ${dlg}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${co_remaining_balance_locator.btn_dialog_action}    visible    timeout=4s
    IF    ${dlg}
        ${msg}=    Get Text    css=[role='dialog']:has([data-testid='button-close'])
        Log    Post-edit dialog: ${msg}    console=True
        Take Screenshot    filename=EMBED
        Click    ${co_remaining_balance_locator.btn_dialog_action}
        Sleep    1s
    END
    Take Screenshot    filename=EMBED


# ── FINP2P-657: Import Error Log keywords ──────────────────────────────────────────────────────

Import File And Wait For Result
    [Arguments]    ${file_path}
    # Uploads the file via the Import button and waits for the result dialog to appear.
    # The result dialog appears for both success and failure imports.
    ${upload}=    Promise To Upload File    ${file_path}
    Click element when ready    ${co_remaining_balance_locator.btn_import}
    Wait For    ${upload}
    # [role='dialog'] container reports as 'hidden' to Playwright despite isopen="true" in DOM.
    # Headless UI CSS rendering issue — see automation_gotchas.md (FINP2P-657, 2026-07-08).
    # Wait for the inner OK button which Playwright correctly evaluates as visible.
    Wait For Elements State
    ...    ${co_remaining_balance_locator.btn_dialog_action}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Take Screenshot    filename=EMBED

Get Import Result Text
    # Returns full text of the import result dialog.
    ${text}=    Get Text    ${co_remaining_balance_locator.lbl_import_result}
    Log    Import result dialog text: ${text}    console=True
    RETURN    ${text}

Assert Import Result Contains
    [Arguments]    ${keyword}
    ${text}=    Get Import Result Text
    Should Contain    ${text}    ${keyword}    ignore_case=True
    ...    msg=Expected "${keyword}" in import result dialog but got: ${text}

Assert Import Summary
    [Arguments]    ${imported}    ${failed}
    # Popup format (confirmed from live run 2026-07-08):
    # "Imported successfully: X row(s) Failed: Y row(s)"
    ${text}=    Get Import Result Text
    Should Contain    ${text}    Imported successfully: ${imported}    ignore_case=True
    ...    msg=Expected "Imported successfully: ${imported}" in: ${text}
    Should Contain    ${text}    Failed: ${failed}    ignore_case=True
    ...    msg=Expected "Failed: ${failed}" in: ${text}

Assert Download Log Button Visible
    Wait For Elements State
    ...    ${co_remaining_balance_locator.btn_download_log}    visible    timeout=${DEFAULT_TIMEOUT}
    Log    Download Log button is visible as expected    console=True

Assert Download Log Button Not Visible
    # TBD (FINP2P-657 TC015): Dev confirmation needed — button may be hidden or absent on full success.
    ${visible}=    Run Keyword And Return Status
    ...    Wait For Elements State
    ...    ${co_remaining_balance_locator.btn_download_log}    visible    timeout=3s
    Should Be True    not ${visible}
    ...    msg=Download Log button should NOT be visible on full-success import

Dismiss Import Result Popup
    # Clicks the OK button (button-close) on the import result dialog and waits for it to close.
    # Wait on btn_dialog_action hidden (not lbl_import_result) — the dialog container is always
    # reported as hidden by Playwright even when open (Headless UI CSS issue, 2026-07-08).
    Click element when ready    ${co_remaining_balance_locator.btn_dialog_action}
    Wait For Elements State
    ...    ${co_remaining_balance_locator.btn_dialog_action}    hidden    timeout=${DEFAULT_TIMEOUT}

Click Download Log And Get File Content
    # Intercepts the blob URL created by the Download Log button.
    # Most SPA apps (Vue/React) generate a Blob then call URL.createObjectURL — we override
    # that to capture the text content before the browser starts the download.
    # Returns the log file content as a string.
    # If the app uses a direct HTTP link instead of a blob, falls back to empty string
    # (see automation_gotchas.md — update keyword if capture fails).
    Evaluate JavaScript    css=body
    ...    () => {
    ...        window.__dlContent = null;
    ...        const orig = URL.createObjectURL;
    ...        URL.createObjectURL = function(blob) {
    ...            const url = orig.call(URL, blob);
    ...            blob.text().then(function(t) { window.__dlContent = t; });
    ...            return url;
    ...        };
    ...    }
    Click    ${co_remaining_balance_locator.btn_download_log}
    Wait Until Keyword Succeeds    10x    1s    _Poll Download Content Captured
    ${content}=    Evaluate JavaScript    css=body    () => window.__dlContent || ''
    Log    Log file content (blob intercept):\n${content}    console=True
    RETURN    ${content}

_Poll Download Content Captured
    # Internal helper — retried by Wait Until Keyword Succeeds.
    ${c}=    Evaluate JavaScript    css=body    () => window.__dlContent
    Should Not Be Equal    ${c}    ${None}
    ...    msg=Blob download content not yet captured — retrying

Assert Log Contains
    [Arguments]    ${content}    ${keyword}
    Should Contain    ${content}    ${keyword}    ignore_case=True
    ...    msg=Expected "${keyword}" in log file but it was absent. Log:\n${content}

Assert Log Not Contains
    [Arguments]    ${content}    ${keyword}
    Should Not Contain    ${content}    ${keyword}    ignore_case=True
    ...    msg="${keyword}" should NOT appear in log file. Log:\n${content}

Cleanup All Three Stores
    # Deletes WF-PATTAYA, WF-TRAD, and WFSP-LARDPRAO records if they exist.
    # Safe to call even when no records exist (no-op per store).
    Run Keyword And Ignore Error    Delete Remaining Balance Row If Exists    ${RB_SUPPLIER_SITE}
    Run Keyword And Ignore Error    Delete Remaining Balance Row If Exists    ${RB_SUPPLIER_SITE_2}
    Run Keyword And Ignore Error    Delete Remaining Balance Row If Exists    ${RB_SUPPLIER_SITE_3}

Cleanup Import Error Log Teardown
    # Standard teardown for FINP2P-657 test cases:
    # Navigates back to list and deletes all three store records before closing.
    Run Keyword And Ignore Error    Navigate To Remaining Balance List
    Run Keyword And Ignore Error    Cleanup All Three Stores
    Default test teardown

Create Inactive Record For Duplicate Test
    [Arguments]    ${supplier_site}    ${store_number}    ${cost_center}    ${store_type}
    # Imports a valid 1-row file to create an Inactive record, used as pre-condition for duplicate tests.
    # Caller must already be on the Remaining Balance list page.
    Delete Remaining Balance Row If Exists    ${supplier_site}
    ${spec}=    Set Variable
    ...    ${supplier_site},${store_number},${cost_center},${store_type},offset,30,1000000.13
    ${file}=    Create Multi Row Import File
    ...    ${GENERATED_DIR}${/}precond_${supplier_site}.xlsx
    ...    ${spec}
    Import File And Wait For Result    ${file}
    # Dismiss the success dialog
    ${dlg}=    Run Keyword And Return Status
    ...    Wait For Elements State    ${co_remaining_balance_locator.btn_dialog_action}    visible    timeout=6s
    IF    ${dlg}    Click    ${co_remaining_balance_locator.btn_dialog_action}
    Wait For Elements State
    ...    //table//tbody//tr[td[contains(normalize-space(),'${supplier_site}')]]
    ...    visible    timeout=10s
    Log    Pre-condition: ${supplier_site} Inactive record created    console=True
