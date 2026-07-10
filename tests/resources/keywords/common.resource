*** Settings ***
Library     Browser
Library     OperatingSystem
Variables   ../variables/common_variables.yaml
Variables   ../locators/login_locators.yaml


*** Keywords ***
Open Browser To App
    New Browser    chromium    headless=${HEADLESS}
    New Context    viewport={'width': 1440, 'height': 900}
    New Page    ${BASE_URL}
    Wait For Elements State    css=body    attached    timeout=${PAGE_LOAD_TIMEOUT}

Close App Browser
    Close Browser    ALL

Login As
    [Arguments]    ${username}    ${password}
    Wait For Elements State    ${LOGIN_USERNAME_FIELD}    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Fill Text    ${LOGIN_USERNAME_FIELD}    ${username}
    Click    ${LOGIN_CONTINUE_BTN}
    Wait For Elements State    ${LOGIN_PASSWORD_FIELD}    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Fill Text    ${LOGIN_PASSWORD_FIELD}    ${password}
    Click    ${LOGIN_CONTINUE_BTN}
    Sleep    3s

Logout
    Click    ${LOGOUT_BTN}
    Wait For Elements State    ${LOGIN_USERNAME_FIELD}    visible    timeout=${PAGE_LOAD_TIMEOUT}

Navigate To Feature
    [Arguments]    ${nav_locator}
    Click    ${nav_locator}
    Wait For Elements State    css=body    attached    timeout=${DEFAULT_TIMEOUT}

Today As String
    ${date}=    Get Current Date    result_format=%Y-%m-%d
    RETURN    ${date}
