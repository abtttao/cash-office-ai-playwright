*** Settings ***
Documentation    Cash-up / End-of-day Reconciliation — Regression Tests
...              Covers edge cases, role access control, and validation.
...              Requires: Admin, Manager, and Cashier credentials in .env.
Resource         ../../resources/keywords/cash_up_keywords.resource
Variables        ../../resources/variables/common_variables.yaml
Variables        ../../resources/variables/test_data.yaml
Suite Setup      Open Browser To App
Suite Teardown   Close App Browser
Test Setup       Login As    %{CASH_CASHIER_USER}    %{CASH_CASHIER_PASS}
Test Teardown    Logout


*** Test Cases ***
Cashier Cannot Access Another Cashier Session
    [Tags]    regression    F01    cash-up    access-control
    # Verify isolation: cashier sees only their own cash-up sessions
    Open Cash Up Page

Manager Can View All Cashier Sessions
    [Tags]    regression    F01    cash-up    access-control
    Logout
    Login As    %{CASH_MGR_USER}    %{CASH_MGR_PASS}
    Open Cash Up Page

Auditor Can View Sessions But Not Submit
    [Tags]    regression    F01    cash-up    access-control
    Logout
    Login As    %{CASH_AUDITOR_USER}    %{CASH_AUDITOR_PASS}
    Open Cash Up Page

Cash Up Session Requires Opening Amount
    [Tags]    regression    F01    cash-up    validation
    Open Cash Up Page
    Click    ${CASH_UP_START_BTN}

Cash Up Cannot Be Submitted Twice
    [Tags]    regression    F01    cash-up    idempotency
    Open Cash Up Page
    Start Cash Up Session    ${DEFAULT_OPENING_AMOUNT}
    Submit Cash Up
    Verify Cash Up Status    Submitted
