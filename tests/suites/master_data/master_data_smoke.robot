*** Settings ***
Documentation       Master Data — Smoke Tests
...                 Verifies that Master Data sub-menu pages load correctly for the Admin role.
...
...                 PRE-RUN CHECKLIST (run /run-readiness first):
...                 - Locators in co_remaining_balance_locators.yaml must be verified
...                   via /find-locator — all form field locators are currently empty stubs.
...                 - CASH_ADMIN_USER and CASH_ADMIN_PASS must be set in .env
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/settings/master_data_settings.resource
Resource            ../../resources/keywords/login_keywords.resource
Variables           ../../resources/variables/test_data.yaml


*** Test Cases ***
TC_SMOKE_MD_001: Remaining Balance Page Loads For Admin
    [Documentation]    Admin navigates to Master Data → Remaining Balance.
    ...                URL confirmed from live app: /data-management/remainingbalance/list
    ...                NOTE: Sidebar globe icon title attr unconfirmed — using direct URL navigation.
    ...                Replace Go To with Click master data / Click master data menu once
    ...                lbl_master_data locator is verified via /find-locator.
    [Tags]             smoke    master_data    remaining_balance    role-admin
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Go To    ${BASE_URL}/data-management/remainingbalance/list
    Verify Remaining Balance Page Loaded
    [Teardown]    Default test teardown

TC_SMOKE_MD_002: Admin Can Open New Remaining Balance Form And Fill Data
    [Documentation]    Admin clicks New on the Remaining Balance list page, fills the form
    ...                with test data, and submits.
    ...
    ...                Test data:
    ...                  Supplier Site : ${RB_SUPPLIER_SITE}
    ...                  Store Number  : ${RB_STORE_NUMBER}
    ...                  Cost Center   : ${RB_COST_CENTER}
    ...                  Store Type    : ${RB_STORE_TYPE}
    ...                  Effective Date: today + 30 days (computed at runtime)
    ...                  Fixed Float   : ${RB_FIXED_FLOAT}
    ...
    ...                BLOCKED: all form locators in co_remaining_balance_locators.yaml are
    ...                empty stubs — run /find-locator before executing this test.
    [Tags]             smoke    master_data    remaining_balance    role-admin    skip
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Go To    ${BASE_URL}/data-management/remainingbalance/list
    Verify Remaining Balance Page Loaded
    Click New Button
    Fill Remaining Balance Form
    ...    supplier_site=${RB_SUPPLIER_SITE}
    ...    store_number=${RB_STORE_NUMBER}
    ...    cost_center=${RB_COST_CENTER}
    ...    store_type=${RB_STORE_TYPE}
    ...    fixed_float=${RB_FIXED_FLOAT}
    Submit Remaining Balance Form
    [Teardown]    Default test teardown
