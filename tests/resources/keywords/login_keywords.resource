*** Settings ***
Resource     common.resource
Variables    ../locators/login_locators.yaml


*** Keywords ***
Open Login Page
    New Browser    chromium    headless=${HEADLESS}
    New Context    viewport={'width': 1440, 'height': 900}
    New Page    ${BASE_URL}
    Wait Until Keyword Succeeds    3x    10s
    ...    Wait For Elements State    ${LOGIN_USERNAME_FIELD}    visible    timeout=15s

Login With Credentials
    [Arguments]    ${username}    ${password}
    Wait For Elements State    ${LOGIN_USERNAME_FIELD}    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Wait For Elements State    ${LOGIN_CONTINUE_BTN}    enabled    timeout=${PAGE_LOAD_TIMEOUT}
    Fill Text    ${LOGIN_USERNAME_FIELD}    ${username}
    Take Screenshot    filename=EMBED
    Click    ${LOGIN_CONTINUE_BTN}
    Wait For Elements State    ${LOGIN_PASSWORD_FIELD}    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Wait For Elements State    ${LOGIN_CONTINUE_BTN}    enabled    timeout=${PAGE_LOAD_TIMEOUT}
    Fill Text    ${LOGIN_PASSWORD_FIELD}    ${password}
    Take Screenshot    filename=EMBED
    Click    ${LOGIN_CONTINUE_BTN}
    Sleep    5s

Verify Login Successful
    Wait For Elements State    ${POST_LOGIN_INDICATOR}    attached    timeout=${PAGE_LOAD_TIMEOUT}
    Sleep    3s
    ${url}=    Get Url
    Should Not Contain    ${url}    onelogin.com
    Should Contain        ${url}    ppe-cash-office.lotuss.com
    Log    Logged in — current URL: ${url}    console=True

Verify Login Failed
    Sleep    3s
    ${url}=    Get Url
    Should Contain    ${url}    onelogin.com
