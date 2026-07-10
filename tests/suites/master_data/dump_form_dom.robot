*** Settings ***
Documentation       Inspect: click Delete on existing row to discover confirmation dialog.
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/settings/master_data_settings.resource
Resource            ../../resources/keywords/login_keywords.resource
Library             OperatingSystem
Library             Browser


*** Test Cases ***
DUMP_MD_002: Inspect Delete Confirmation Dialog
    [Tags]             explore    master_data
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Go To    ${BASE_URL}/data-management/remainingbalance/list
    Wait For Elements State    //body    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Take Screenshot

    # Click any existing row to select it (first data row in table)
    Click    //table//tbody//tr[1]
    Sleep    0.5s
    Take Screenshot

    # Click Delete
    Click    [data-testid='button-delete']
    Sleep    2s
    Take Screenshot

    # Dump whatever appeared after Delete click
    ${after_delete}=    Evaluate JavaScript    //body
    ...    (el) => {
    ...        const dialogs = document.querySelectorAll('[role="dialog"], [role="alertdialog"], .modal, .swal2-container, [class*="confirm"], [class*="Confirm"]');
    ...        const alerts = document.querySelectorAll('[class*="alert"], [class*="Alert"]');
    ...        const buttons = [...document.querySelectorAll('button')].filter(b => b.offsetParent).map(b => ({
    ...            text: b.innerText.trim(),
    ...            testid: b.getAttribute('data-testid')||'',
    ...            cls: b.className.substring(0,60)
    ...        }));
    ...        return JSON.stringify({
    ...            dialogs: [...dialogs].map(d => d.outerHTML.substring(0,500)),
    ...            visibleButtons: buttons
    ...        }, null, 2);
    ...    }
    Create File    ${CURDIR}${/}..${/}..${/}..${/}reports${/}delete_dialog_dump.txt    ${after_delete}
    Log    Delete dialog dump saved    console=True
    [Teardown]    Default test teardown
