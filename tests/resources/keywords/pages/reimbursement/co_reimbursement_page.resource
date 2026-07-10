*** Settings ***
Library    Browser
Resource   ../../common/cpwebcommon.resource
Resource   ../../navigation/co_nav_page.resource
Variables  ../../../locators/paid_out/co_nav_locators.yaml
Variables  ../../../locators/reimbursement/co_reimbursement_locators.yaml


*** Keywords ***
Verify Reimbursement Card On Homepage
    # Asserts the Reimbursement quick-access card is visible on the home page.
    # Call immediately after Verify Login Successful — no navigation needed.
    Wait For Elements State
    ...    ${co_reimbursement_locator.lnk_homepage_reimbursement}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Take Screenshot    filename=EMBED

Verify Reimbursement In Sidebar
    # Expands the Paid Out accordion and asserts the Reimbursement label is visible.
    Click paid out
    Wait For Elements State
    ...    ${co_reimbursement_locator.lnk_sidebar_reimbursement}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Take Screenshot    filename=EMBED

Navigate To Reimbursement Via Sidebar
    # Full navigation: expand Paid Out → click Reimbursement → wait for page.
    Click paid out
    Wait For Elements State
    ...    ${co_reimbursement_locator.lnk_sidebar_reimbursement}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Click    ${co_reimbursement_locator.lnk_sidebar_reimbursement}
    Wait For Elements State
    ...    ${co_reimbursement_locator.lbl_page_header}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Log    Navigated to Reimbursement page    console=True
    Take Screenshot    filename=EMBED

Assert Cash Receipt Button Visible
    Wait For Elements State
    ...    ${co_reimbursement_locator.btn_cash_receipt}
    ...    visible    timeout=5s
    Log    Cash Receipt button IS visible — role has permission    console=True
    Take Screenshot    filename=EMBED

Assert Cash Receipt Button Not Visible
    # Uses Run Keyword And Return Status so the test does not fail on element-not-found;
    # asserts false to confirm the button is absent for roles that must not see it.
    ${shown}=    Run Keyword And Return Status
    ...    Wait For Elements State
    ...    ${co_reimbursement_locator.btn_cash_receipt}    visible    timeout=3s
    Should Not Be True    ${shown}
    ...    msg=Cash Receipt button must NOT be visible for Store User role but it was found
    Log    Cash Receipt button is NOT visible — correct for Store User role    console=True
    Take Screenshot    filename=EMBED
