*** Settings ***
Documentation    Cash-up / End-of-day Reconciliation — Smoke Tests
...              Covers the critical path: open a cash-up session and submit it.
...              Requires: Cashier role credentials in .env, valid branch in PPE.
Resource         ../../resources/keywords/cash_up_keywords.resource
Variables        ../../resources/variables/common_variables.yaml
Variables        ../../resources/variables/test_data.yaml
Suite Setup      Open Browser To App
Suite Teardown   Close App Browser
Test Setup       Login As    %{CASH_CASHIER_USER}    %{CASH_CASHIER_PASS}
Test Teardown    Logout


*** Test Cases ***
Cashier Can Open Cash Up Page
    [Tags]    smoke    F01    cash-up
    Open Cash Up Page

Cashier Can Start A Cash Up Session
    [Tags]    smoke    F01    cash-up
    Open Cash Up Page
    Start Cash Up Session    ${DEFAULT_OPENING_AMOUNT}

Cashier Can Submit A Cash Up Session
    [Tags]    smoke    F01    cash-up
    Open Cash Up Page
    Start Cash Up Session    ${DEFAULT_OPENING_AMOUNT}
    Submit Cash Up
    Verify Cash Up Status    Submitted
