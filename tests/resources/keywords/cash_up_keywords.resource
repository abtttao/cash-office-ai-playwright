*** Settings ***
Resource    common.resource
Variables   ../locators/cash_up_locators.yaml


*** Keywords ***
Open Cash Up Page
    Navigate To Feature    ${CASH_UP_NAV_LINK}
    Wait For Elements State    ${CASH_UP_PAGE_HEADER}    visible    timeout=${DEFAULT_TIMEOUT}

Start Cash Up Session
    [Arguments]    ${opening_amount}
    Click          ${CASH_UP_START_BTN}
    Wait For Elements State    ${CASH_UP_AMOUNT_FIELD}    visible    timeout=${DEFAULT_TIMEOUT}
    Fill Text      ${CASH_UP_AMOUNT_FIELD}    ${opening_amount}

Submit Cash Up
    Click    ${CASH_UP_SUBMIT_BTN}
    Wait For Elements State    ${CASH_UP_SUCCESS_INDICATOR}    visible    timeout=${PAGE_LOAD_TIMEOUT}

Verify Cash Up Status
    [Arguments]    ${expected_status}
    ${actual}=    Get Text    ${CASH_UP_STATUS_LABEL}
    Should Be Equal    ${actual}    ${expected_status}

Cancel Cash Up Session
    Click    ${CASH_UP_CANCEL_BTN}
    Wait For Elements State    ${CASH_UP_PAGE_HEADER}    visible    timeout=${DEFAULT_TIMEOUT}
