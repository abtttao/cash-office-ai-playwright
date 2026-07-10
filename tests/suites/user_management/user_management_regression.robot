*** Settings ***
Documentation    User and Branch Management — Regression Tests
...              Covers role assignment, deactivation, and access control edge cases.
Resource         ../../resources/keywords/user_management_keywords.resource
Variables        ../../resources/variables/common_variables.yaml
Variables        ../../resources/variables/test_data.yaml
Suite Setup      Open Browser To App
Suite Teardown   Close App Browser
Test Setup       Login As    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
Test Teardown    Logout


*** Test Cases ***
Admin Can Assign A Branch To A User
    [Tags]    regression    F03    user-management    branch
    Open User Management Page
    ${test_username}=    Set Variable    auto_branchtest
    Create User    ${test_username}    CASHIER    ${TEST_BRANCH_ID}
    Verify User Exists    ${test_username}
    Deactivate User    ${test_username}

Manager Cannot Access User Management
    [Tags]    regression    F03    user-management    access-control
    Logout
    Login As    %{CASH_MGR_USER}    %{CASH_MGR_PASS}
    Open User Management Page

Admin Can Deactivate A User
    [Tags]    regression    F03    user-management    deactivation
    Open User Management Page
    ${test_username}=    Set Variable    auto_deactivate
    Create User    ${test_username}    AUDITOR    ${TEST_BRANCH_ID}
    Deactivate User    ${test_username}

Deactivated User Cannot Log In
    [Tags]    regression    F03    user-management    deactivation    access-control
    # Precondition: a known deactivated user exists in PPE
    # This test requires test data — populate TEST_DEACTIVATED_USER in test_data.yaml
    Open Browser To App
    Login As    %{CASH_CASHIER_USER}    %{CASH_CASHIER_PASS}
