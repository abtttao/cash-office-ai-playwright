*** Settings ***
Documentation       Paid Out — Regression Tests
...                 Full approval workflows:
...                 TC_REGRESSION_PO_001: Create (StoreUser) → Approve (SupCash) → Approve (SM) → Final Approve (HOM)
...                 Requires: valid test data in tests/resources/testdata/paid_out/invoice_data_ppe.yaml
...                 Requires: all role accounts in .env (CASH_STOREUSER/SUPCASH/SM/RMD/HOM)
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/settings/paid_out_settings.resource
Resource            ../../resources/keywords/login_keywords.resource
Variables           ../../resources/testdata/paid_out/invoice_data_ppe.yaml
Test Teardown       Default test teardown


*** Test Cases ***
TC_REGRESSION_PO_001: Full Approval Flow StoreUser to HOM
    [Documentation]    Creates an invoice as StoreUser, approves through SupCash → SM → HOM.
    ...                Verifies final Validated status in Manage Invoice.
    ...                PREREQUISITE: Fill in invoice_data_ppe.yaml with real PPE data before running.
    [Tags]             regression    paid_out    approval_flow
    ${test_data}=    Set Variable    ${TC_REGRESSION_PO_001}

    # Step 1: StoreUser creates invoice
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_create_invoice}
    Click choose bu type ${test_data.invoice_info.business_unit}
    Enter header information to create invoice    ${test_data}    ${None}
    ${total_amount_data}=    Enter data in lines to create invoice    ${test_data}
    Verify total of paid amount, base amount, include vat amount, vat and wht amount    ${total_amount_data}
    Click action button    ${co_create_invoice_paid_out_label.buttons.lbl_save_and_create_next}
    Verify popup invoice has been created is visible
    Click ok in success pop up
    Close All Browsers

    # Step 2: SupCash approves (sends to next level)
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_pending_invoice}
    Click select invoice row    ${test_data.invoice_info.invoice_number.code}
    Click view invoice
    Click approve button
    Verify approved popup is visible
    Close All Browsers

    # Step 3: SM approves
    Open Login Page
    Login With Credentials    %{CASH_SM_USER}    %{CASH_SM_PASS}
    Verify Login Successful
    Approve invoice as intermediate approver    ${test_data.invoice_info.invoice_number.code}
    Close All Browsers

    # Step 4: HOM final approval (Bug B3 fixed: login verification included)
    Open Login Page
    Login With Credentials    %{CASH_HOM_USER}    %{CASH_HOM_PASS}
    Verify Login Successful
    Approve invoice as final approver    ${test_data.invoice_info.invoice_number.code}
    Close All Browsers

    # Step 5: StoreUser verifies Validated status in Manage Invoice
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_manage_invoice}
    Search and view invoice    ${test_data}
    Verify voucher number    ${test_data}
    Verify total of paid amount, base amount, include vat amount, vat and wht amount    ${total_amount_data}
    Close All Browsers


TC_REGRESSION_PO_002: Cancel Invoice Flow
    [Documentation]    StoreUser creates invoice, SupCash cancels it.
    ...                Verifies Canceled status in Manage Invoice.
    [Tags]             regression    paid_out    cancel_flow
    ${test_data}=    Set Variable    ${TC_SMOKE_PO_001}

    # Step 1: StoreUser creates invoice
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_create_invoice}
    Click choose bu type ${test_data.invoice_info.business_unit}
    Enter header information to create invoice    ${test_data}    ${None}
    Enter data in lines to create invoice    ${test_data}
    Click action button    ${co_create_invoice_paid_out_label.buttons.lbl_save_and_create_next}
    Verify popup invoice has been created is visible
    Click ok in success pop up
    Close All Browsers

    # Step 2: SupCash cancels invoice
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Cancel invoice    ${test_data.invoice_info.invoice_number.code}
    Close All Browsers

    # Step 3: StoreUser verifies Canceled status
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_manage_invoice}
    Search and view invoice    ${test_data}
    Verify invoice status is canceled    ${test_data.invoice_info.invoice_number.code}
    Close All Browsers


TC_REGRESSION_PO_003: Reject Invoice Flow
    [Documentation]    StoreUser creates invoice, SupCash rejects it.
    [Tags]             regression    paid_out    reject_flow
    ${test_data}=    Set Variable    ${TC_SMOKE_PO_001}

    # Step 1: StoreUser creates invoice
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Click paid out
    Click paid out menu ${co_nav_label.btn_create_invoice}
    Click choose bu type ${test_data.invoice_info.business_unit}
    Enter header information to create invoice    ${test_data}    ${None}
    Enter data in lines to create invoice    ${test_data}
    Click action button    ${co_create_invoice_paid_out_label.buttons.lbl_save_and_create_next}
    Verify popup invoice has been created is visible
    Click ok in success pop up
    Close All Browsers

    # Step 2: SupCash rejects invoice
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Reject invoice    ${test_data.invoice_info.invoice_number.code}
    Close All Browsers
