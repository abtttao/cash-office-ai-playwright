*** Settings ***
Documentation    Safe Management — Regression Tests
...              Covers safe count, balance validation, and access control.
Resource         ../../resources/keywords/safe_management_keywords.resource
Variables        ../../resources/variables/common_variables.yaml
Variables        ../../resources/variables/test_data.yaml
Suite Setup      Open Browser To App
Suite Teardown   Close App Browser
Test Setup       Login As    %{CASH_MGR_USER}    %{CASH_MGR_PASS}
Test Teardown    Logout


*** Test Cases ***
Safe Drop Updates Safe Balance
    [Tags]    regression    F02    safe-management    balance
    Open Safe Management Page
    ${balance_before}=    Get Text    ${SAFE_BALANCE_DISPLAY}
    Create Safe Drop    ${DEFAULT_SAFE_DROP_AMOUNT}
    Verify Safe Balance    ${balance_before}

Cashier Cannot Access Safe Management
    [Tags]    regression    F02    safe-management    access-control
    Logout
    Login As    %{CASH_CASHIER_USER}    %{CASH_CASHIER_PASS}
    Open Safe Management Page

Manager Can Start And Submit A Safe Count
    [Tags]    regression    F02    safe-management    safe-count
    Open Safe Management Page
    Start Safe Count
    Submit Safe Count
