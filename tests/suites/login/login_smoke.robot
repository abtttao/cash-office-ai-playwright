*** Settings ***
Documentation       Login — Smoke Tests
...                 Verifies OneLogin SSO login for all PPE test roles.
...                 Flow: username → Continue → password → Continue → app redirect.
...                 Credentials loaded from .env — see .env.example for variable names.
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/keywords/login_keywords.resource
Variables           ../../resources/variables/common_variables.yaml
Suite Teardown      Close Browser    ALL


*** Test Cases ***
Login Page Is Reachable
    [Documentation]    Navigate to app, confirm it redirects to OneLogin and shows the username field.
    [Tags]             smoke    login
    Open Login Page
    Wait For Elements State    ${LOGIN_USERNAME_FIELD}    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Wait For Elements State    ${LOGIN_CONTINUE_BTN}    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Take Screenshot
    [Teardown]    Close Browser    ALL

ITAdmin Can Log In Successfully
    [Documentation]    ITAdmin (anuwat.bunrueang) — full access account.
    [Tags]             smoke    login    role-itadmin
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Verify Login Successful
    Take Screenshot
    [Teardown]    Close Browser    ALL

StoreUser Can Log In Successfully
    [Documentation]    StoreUser role — store-level view/entry only.
    [Tags]             smoke    login    role-storeuser
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Take Screenshot
    [Teardown]    Close Browser    ALL

SUPCASH Can Log In Successfully
    [Documentation]    SUPCASH role — Supervisor Cash, store approvals.
    [Tags]             smoke    login    role-supcash
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Take Screenshot
    [Teardown]    Close Browser    ALL

SM Can Log In Successfully
    [Documentation]    SM role — Store Manager, approve up to 10,000 THB.
    [Tags]             smoke    login    role-sm
    Open Login Page
    Login With Credentials    %{CASH_SM_USER}    %{CASH_SM_PASS}
    Verify Login Successful
    Take Screenshot
    [Teardown]    Close Browser    ALL

AM Can Log In Successfully
    [Documentation]    AM role — Area Manager, higher approval tier.
    [Tags]             smoke    login    role-am
    Open Login Page
    Login With Credentials    %{CASH_AM_USER}    %{CASH_AM_PASS}
    Verify Login Successful
    Take Screenshot
    [Teardown]    Close Browser    ALL

RMD Can Log In Successfully
    [Documentation]    RMD role — Regional MD, highest store approval tier.
    [Tags]             smoke    login    role-rmd
    Open Login Page
    Login With Credentials    %{CASH_RMD_USER}    %{CASH_RMD_PASS}
    Verify Login Successful
    Take Screenshot
    [Teardown]    Close Browser    ALL

Invalid Password Is Rejected
    [Documentation]    Wrong password stays on OneLogin — does not redirect to the app.
    [Tags]             smoke    login    negative
    Open Login Page
    Login With Credentials    %{CASH_ADMIN_USER}    wrong_password
    Verify Login Failed
    Take Screenshot
    [Teardown]    Close Browser    ALL
