*** Settings ***
Documentation       Reimbursement — Smoke Tests :: FINP2P-606
...
...                 Verifies that the Reimbursement menu is accessible on the homepage
...                 and sidebar, and that the Cash Receipt button visibility is correctly
...                 gated by role (Store User must NOT see it; SUPCASH and SM must see it).
...
...                 Jira: https://lotusretails.atlassian.net/browse/FINP2P-606
...                 TC IDs: TC_CO_R10_201 – TC_CO_R10_205
...
...                 ⚠ Pre-run: execute /run-readiness and verify locators marked
...                   with ⚠ in co_reimbursement_locators.yaml using /find-locator.
Library             ${CURDIR}${/}..${/}..${/}..${/}scripts${/}env_loader.py
Resource            ../../resources/settings/reimbursement_settings.resource
Resource            ../../resources/keywords/login_keywords.resource


*** Test Cases ***
TC_CO_R10_201: Verify Reimbursement Menu On Homepage
    [Documentation]    Category: 08. Reimbursement menu
    ...                After login as SUPCASH, the Reimbursement quick-access card
    ...                must be visible on the home page under the Paid Out section.
    ...                No sidebar interaction required — homepage tile check only.
    [Tags]             smoke    reimbursement    homepage    FINP2P-606
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Verify Reimbursement Card On Homepage
    [Teardown]    Default test teardown

TC_CO_R10_202: Verify Reimbursement Menu On Sidebar
    [Documentation]    Category: 08. Reimbursement menu
    ...                After login as SUPCASH, clicking the Paid Out sidebar icon must
    ...                reveal the Reimbursement label in the accordion sub-menu.
    [Tags]             smoke    reimbursement    sidebar    FINP2P-606
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Verify Reimbursement In Sidebar
    [Teardown]    Default test teardown

TC_CO_R10_203: Role Store User Cannot See Cash Receipt Button
    [Documentation]    Category: 08. Reimbursement menu
    ...                Store User (STOREUSER role) navigates to the Reimbursement page.
    ...                The page must be accessible, but the Cash Receipt button
    ...                (กดเพื่อยืนยันเติมเงิน) must NOT be visible for this role.
    [Tags]             smoke    reimbursement    role    role-storeuser    FINP2P-606
    Open Login Page
    Login With Credentials    %{CASH_STOREUSER_USER}    %{CASH_STOREUSER_PASS}
    Verify Login Successful
    Navigate To Reimbursement Via Sidebar
    Assert Cash Receipt Button Not Visible
    [Teardown]    Default test teardown

TC_CO_R10_204: Role Supcash Can See Cash Receipt Button
    [Documentation]    Category: 08. Reimbursement menu
    ...                SUPCASH role navigates to the Reimbursement page.
    ...                Both the Reimbursement page content and the Cash Receipt button
    ...                (กดเพื่อยืนยันเติมเงิน) must be visible.
    [Tags]             smoke    reimbursement    role    role-supcash    FINP2P-606
    Open Login Page
    Login With Credentials    %{CASH_SUPCASH_USER}    %{CASH_SUPCASH_PASS}
    Verify Login Successful
    Navigate To Reimbursement Via Sidebar
    Assert Cash Receipt Button Visible
    [Teardown]    Default test teardown

TC_CO_R10_205: Role SM Can See Cash Receipt Button
    [Documentation]    Category: 08. Reimbursement menu
    ...                SM (Store Manager) role navigates to the Reimbursement page.
    ...                Both the Reimbursement page content and the Cash Receipt button
    ...                (กดเพื่อยืนยันเติมเงิน) must be visible.
    [Tags]             smoke    reimbursement    role    role-sm    FINP2P-606
    Open Login Page
    Login With Credentials    %{CASH_SM_USER}    %{CASH_SM_PASS}
    Verify Login Successful
    Navigate To Reimbursement Via Sidebar
    Assert Cash Receipt Button Visible
    [Teardown]    Default test teardown
