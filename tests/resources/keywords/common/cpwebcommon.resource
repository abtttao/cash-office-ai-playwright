*** Settings ***
Library    Browser
Library    String
Library    OperatingSystem


*** Keywords ***
Click element when ready
    [Arguments]    ${locator}    ${target_replace}=empty    ${replace_string}=***replace***    ${timeout}=${DEFAULT_TIMEOUT}
    IF    '${target_replace}' != 'empty'
        ${locator}=    Replace String    ${locator}    ${replace_string}    ${target_replace}
    END
    Wait Until Keyword Succeeds    ${RETRY_COUNT}    ${RETRY_INTERVAL}
    ...    _Click element core    ${locator}    ${timeout}

_Click element core
    [Arguments]    ${locator}    ${timeout}
    Wait For Elements State    ${locator}    visible    timeout=${timeout}
    Wait For Elements State    ${locator}    enabled    timeout=${timeout}
    Click    ${locator}

Input text to element when ready
    [Arguments]    ${locator}    ${text}    ${target_replace}=empty    ${replace_string}=***replace***    ${clear}=${TRUE}    ${timeout}=${DEFAULT_TIMEOUT}
    IF    '${target_replace}' != 'empty'
        ${locator}=    Replace String    ${locator}    ${replace_string}    ${target_replace}
    END
    Wait For Elements State    ${locator}    visible    timeout=${timeout}
    Wait For Elements State    ${locator}    enabled    timeout=${timeout}
    IF    ${clear}    Clear Text    ${locator}
    Fill Text    ${locator}    ${text}

Get value from element when ready
    [Arguments]    ${locator}    ${target_replace}=empty    ${replace_string}=***replace***    ${timeout}=${DEFAULT_TIMEOUT}
    IF    '${target_replace}' != 'empty'
        ${locator}=    Replace String    ${locator}    ${replace_string}    ${target_replace}
    END
    Wait For Elements State    ${locator}    visible    timeout=${timeout}
    ${value}=    Get Property    ${locator}    value
    RETURN    ${value}

Get text from element when ready
    [Arguments]    ${locator}    ${target_replace}=empty    ${replace_string}=***replace***    ${timeout}=${DEFAULT_TIMEOUT}
    IF    '${target_replace}' != 'empty'
        ${locator}=    Replace String    ${locator}    ${replace_string}    ${target_replace}
    END
    Wait For Elements State    ${locator}    visible    timeout=${timeout}
    ${text}=    Get Text    ${locator}
    RETURN    ${text}

Wait until element is visible except stale
    [Arguments]    ${locator}    ${target_replace}=empty    ${replace_string}=***replace***    ${timeout}=${DEFAULT_TIMEOUT}
    IF    '${target_replace}' != 'empty'
        ${locator}=    Replace String    ${locator}    ${replace_string}    ${target_replace}
    END
    Wait Until Keyword Succeeds    ${RETRY_COUNT}    ${RETRY_INTERVAL}
    ...    Wait For Elements State    ${locator}    visible    timeout=${timeout}

Clear text by press key
    [Arguments]    ${locator}    ${target_replace}=empty    ${replace_string}=***replace***
    IF    '${target_replace}' != 'empty'
        ${locator}=    Replace String    ${locator}    ${replace_string}    ${target_replace}
    END
    Click    ${locator}
    Keyboard Key    press    Control+A
    Keyboard Key    press    Backspace

Default test teardown
    Run Keyword If Test Failed    Take Screenshot    filename=EMBED
    Close Browser    ALL
