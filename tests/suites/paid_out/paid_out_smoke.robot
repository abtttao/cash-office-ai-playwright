*** Settings ***
Documentation       Paid Out — Smoke Tests
...                 Verifies that Create Invoice, Manage Invoice, and Pending Invoice
...                 pages load successfully for the correct roles.
...                 No actual invoice creation — navigation and page-load only.
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/settings/paid_out_settings.resource
Resource            ../../resources/keywords/login_keywords.resource


*** Test Cases ***
TC_SMOKE_PO_001: Create Invoice Page Loads For StoreUser
    [Documentation]    StoreUser navigates to Paid Out → Create Invoice.
    ...                BU selection page must appear.
    [Tags]             smoke    paid_out    create_invoice
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_create_invoice}
    Wait Until Page Contains Element    ${co_choose_bu_locator.lbl_page_title}    timeout=${PAGE_LOAD_TIMEOUT}
    Capture Page Screenshot    filename=EMBED
    [Teardown]    Close All Browsers

TC_SMOKE_PO_002: Manage Invoice Page Loads For StoreUser
    [Documentation]    StoreUser navigates to Paid Out → Manage Invoice.
    ...                Search form must be present.
    [Tags]             smoke    paid_out    manage_invoice
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_manage_invoice}
    Wait Until Page Contains Element
    ...    ${co_manage_invoice_locator.search_information.buttons.btn_search}
    ...    timeout=${PAGE_LOAD_TIMEOUT}
    Capture Page Screenshot    filename=EMBED
    [Teardown]    Close All Browsers

TC_SMOKE_PO_003: Pending Invoice Page Loads For SUPCASH
    [Documentation]    SUPCASH navigates to Paid Out → Pending Invoice.
    ...                Search and action buttons must be present.
    [Tags]             smoke    paid_out    pending_invoice
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_pending_invoice}
    Wait Until Page Contains Element
    ...    ${co_pending_invoice_locator.buttons.btn_search}
    ...    timeout=${PAGE_LOAD_TIMEOUT}
    Capture Page Screenshot    filename=EMBED
    [Teardown]    Close All Browsers

TC_SMOKE_PO_004: Pending Invoice Page Loads For SM
    [Documentation]    SM navigates to Paid Out → Pending Invoice.
    [Tags]             smoke    paid_out    pending_invoice    role-sm
    Open Login Page
    Login With Credentials    %{CASH_SM_USER}    %{CASH_SM_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_pending_invoice}
    Wait Until Page Contains Element
    ...    ${co_pending_invoice_locator.buttons.btn_search}
    ...    timeout=${PAGE_LOAD_TIMEOUT}
    Capture Page Screenshot    filename=EMBED
    [Teardown]    Close All Browsers

TC_SMOKE_PO_005: Pending Invoice Page Loads For HOM
    [Documentation]    HOM (Head of Management) navigates to Paid Out → Pending Invoice.
    ...                Bug B3 fixed: Verify Login Successful is called for all roles including HOM.
    [Tags]             smoke    paid_out    pending_invoice    role-hom
    Open Login Page
    Login With Credentials    %{CASH_HOM_USER}    %{CASH_HOM_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_pending_invoice}
    Wait Until Page Contains Element
    ...    ${co_pending_invoice_locator.buttons.btn_search}
    ...    timeout=${PAGE_LOAD_TIMEOUT}
    Capture Page Screenshot    filename=EMBED
    [Teardown]    Close All Browsers
