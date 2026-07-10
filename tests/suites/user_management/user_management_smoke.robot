*** Settings ***
Documentation    User and Branch Management — Smoke Tests
...              Covers the critical path: view user list and create a new user.
...              Requires: Admin role credentials in .env.
Resource         ../../resources/keywords/user_management_keywords.resource
Variables        ../../resources/variables/common_variables.yaml
Variables        ../../resources/variables/test_data.yaml
Suite Setup      Open Browser To App
Suite Teardown   Close App Browser
Test Setup       Login As    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
Test Teardown    Logout


*** Test Cases ***
Admin Can Open User Management Page
    [Tags]    smoke    F03    user-management
    Open User Management Page

Admin Can Create A New Cashier User
    [Tags]    smoke    F03    user-management
    Open User Management Page
    ${test_username}=    Set Variable    auto_cashier_smoke
    Create User    ${test_username}    CASHIER    ${TEST_BRANCH_ID}
    Verify User Exists    ${test_username}
    Deactivate User    ${test_username}
