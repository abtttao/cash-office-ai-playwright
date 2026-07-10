*** Settings ***
Documentation    Safe Management — Smoke Tests
...              Covers the critical path: view safe balance and create a safe drop.
...              Requires: Manager role credentials in .env, valid branch in PPE.
Resource         ../../resources/keywords/safe_management_keywords.resource
Variables        ../../resources/variables/common_variables.yaml
Variables        ../../resources/variables/test_data.yaml
Suite Setup      Open Browser To App
Suite Teardown   Close App Browser
Test Setup       Login As    %{CASH_MGR_USER}    %{CASH_MGR_PASS}
Test Teardown    Logout


*** Test Cases ***
Manager Can Open Safe Management Page
    [Tags]    smoke    F02    safe-management
    Open Safe Management Page

Manager Can View Safe Balance
    [Tags]    smoke    F02    safe-management
    Open Safe Management Page
    Wait For Elements State    ${SAFE_BALANCE_DISPLAY}    visible    timeout=${DEFAULT_TIMEOUT}

Manager Can Create A Safe Drop
    [Tags]    smoke    F02    safe-management
    Open Safe Management Page
    Create Safe Drop    ${DEFAULT_SAFE_DROP_AMOUNT}
