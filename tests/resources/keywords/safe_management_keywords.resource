*** Settings ***
Resource    common.resource
Variables   ../locators/safe_management_locators.yaml


*** Keywords ***
Open Safe Management Page
    Navigate To Feature    ${SAFE_MGMT_NAV_LINK}
    Wait For Elements State    ${SAFE_MGMT_PAGE_HEADER}    visible    timeout=${DEFAULT_TIMEOUT}

Create Safe Drop
    [Arguments]    ${amount}
    Click    ${SAFE_DROP_CREATE_BTN}
    Wait For Elements State    ${SAFE_DROP_AMOUNT_FIELD}    visible    timeout=${DEFAULT_TIMEOUT}
    Fill Text    ${SAFE_DROP_AMOUNT_FIELD}    ${amount}
    Click    ${SAFE_DROP_CONFIRM_BTN}
    Wait For Elements State    ${SAFE_DROP_SUCCESS_INDICATOR}    visible    timeout=${PAGE_LOAD_TIMEOUT}

Verify Safe Balance
    [Arguments]    ${expected_balance}
    ${actual}=    Get Text    ${SAFE_BALANCE_DISPLAY}
    Should Be Equal As Numbers    ${actual}    ${expected_balance}

Start Safe Count
    Click    ${SAFE_COUNT_START_BTN}
    Wait For Elements State    ${SAFE_COUNT_FORM}    visible    timeout=${DEFAULT_TIMEOUT}

Submit Safe Count
    Click    ${SAFE_COUNT_SUBMIT_BTN}
    Wait For Elements State    ${SAFE_COUNT_SUCCESS_INDICATOR}    visible    timeout=${PAGE_LOAD_TIMEOUT}
