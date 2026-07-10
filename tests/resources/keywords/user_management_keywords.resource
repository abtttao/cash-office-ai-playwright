*** Settings ***
Resource    common.resource
Variables   ../locators/user_management_locators.yaml


*** Keywords ***
Open User Management Page
    Navigate To Feature    ${USER_MGMT_NAV_LINK}
    Wait For Elements State    ${USER_MGMT_PAGE_HEADER}    visible    timeout=${DEFAULT_TIMEOUT}

Create User
    [Arguments]    ${username}    ${role}    ${branch_id}
    Click    ${USER_CREATE_BTN}
    Wait For Elements State    ${USER_FORM_USERNAME_FIELD}    visible    timeout=${DEFAULT_TIMEOUT}
    Fill Text    ${USER_FORM_USERNAME_FIELD}    ${username}
    Select Options By    ${USER_FORM_ROLE_DROPDOWN}    value    ${role}
    Select Options By    ${USER_FORM_BRANCH_DROPDOWN}    value    ${branch_id}
    Click    ${USER_FORM_SAVE_BTN}
    Wait For Elements State    ${USER_SAVE_SUCCESS_INDICATOR}    visible    timeout=${PAGE_LOAD_TIMEOUT}

Verify User Exists
    [Arguments]    ${username}
    ${result}=    Get Element Count    xpath=//td[normalize-space()='${username}']
    Should Be Equal As Numbers    ${result}    1

Deactivate User
    [Arguments]    ${username}
    Click    xpath=//tr[td[normalize-space()='${username}']]//button[@data-action='deactivate']
    Wait For Elements State    ${USER_DEACTIVATE_CONFIRM_BTN}    visible    timeout=${DEFAULT_TIMEOUT}
    Click    ${USER_DEACTIVATE_CONFIRM_BTN}
    Wait For Elements State    ${USER_DEACTIVATE_SUCCESS_INDICATOR}    visible    timeout=${PAGE_LOAD_TIMEOUT}
