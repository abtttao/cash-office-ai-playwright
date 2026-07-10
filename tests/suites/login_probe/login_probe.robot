*** Settings ***
Documentation       Login probe for Cash Office PPE.
...                 Opens the app, attempts login with Admin credentials from .env,
...                 takes before/after screenshots, and prints all discovered
...                 input fields, buttons, and nav links so locator YAML files
...                 can be populated.
Library             Browser
Library             OperatingSystem
Variables           ../../resources/variables/common_variables.yaml
Suite Setup         Create Directory If Not Exists    ${REPORTS_DIR}
Suite Teardown      Close All Browsers


*** Variables ***
${REPORTS_DIR}      ${CURDIR}${/}..${/}..${/}..${/}reports


*** Test Cases ***
Probe Login Page Elements
    [Documentation]    Navigate to the app and discover all input/button elements on the login page.
    [Tags]             probe    login
    New Browser        browser=${BROWSER}    headless=${HEADLESS}
    New Context        viewport={'width': ${VIEWPORT_WIDTH}, 'height': ${VIEWPORT_HEIGHT}}
    New Page           ${BASE_URL}
    Wait For Elements State    body    visible    timeout=${PAGE_LOAD_TIMEOUT}
    ${title}=          Get Title
    ${url}=            Get Url
    Log    Page title : ${title}    console=True
    Log    Page URL   : ${url}    console=True
    Take Screenshot    filename=${REPORTS_DIR}${/}01_login_page_before.png    fullPage=True
    Log    Screenshot saved: reports/01_login_page_before.png    console=True
    Discover And Log Elements

Login With Admin Credentials
    [Documentation]    Fill the login form with Admin credentials from .env and submit.
    [Tags]             probe    login
    New Browser        browser=${BROWSER}    headless=${HEADLESS}
    New Context        viewport={'width': ${VIEWPORT_WIDTH}, 'height': ${VIEWPORT_HEIGHT}}
    New Page           ${BASE_URL}
    Wait For Elements State    body    visible    timeout=${PAGE_LOAD_TIMEOUT}
    Fill Login Form    %{CASH_ADMIN_USER}    %{CASH_ADMIN_PASS}
    Take Screenshot    filename=${REPORTS_DIR}${/}02_login_page_after.png    fullPage=True
    Log    Screenshot saved: reports/02_login_page_after.png    console=True
    ${url}=            Get Url
    Log    Post-login URL: ${url}    console=True
    Discover Nav Links


*** Keywords ***
Create Directory If Not Exists
    [Arguments]    ${path}
    Create Directory    ${path}

Discover And Log Elements
    [Documentation]    Print attributes of every input and button on the current page.
    Log    --- INPUT FIELDS ---    console=True
    ${inputs}=    Get Elements    input
    FOR    ${i}    ${inp}    IN ENUMERATE    @{inputs}
        ${type}=        Run Keyword And Ignore Error    Get Attribute    ${inp}    type
        ${name}=        Run Keyword And Ignore Error    Get Attribute    ${inp}    name
        ${id}=          Run Keyword And Ignore Error    Get Attribute    ${inp}    id
        ${ph}=          Run Keyword And Ignore Error    Get Attribute    ${inp}    placeholder
        ${tid}=         Run Keyword And Ignore Error    Get Attribute    ${inp}    data-testid
        Log    input[${i}] type=${type}[1]  name=${name}[1]  id=${id}[1]  placeholder=${ph}[1]  data-testid=${tid}[1]    console=True
    END
    Log    --- BUTTONS ---    console=True
    ${buttons}=    Get Elements    button
    FOR    ${i}    ${btn}    IN ENUMERATE    @{buttons}
        ${type}=    Run Keyword And Ignore Error    Get Attribute    ${btn}    type
        ${text}=    Run Keyword And Ignore Error    Get Text    ${btn}
        ${tid}=     Run Keyword And Ignore Error    Get Attribute    ${btn}    data-testid
        Log    button[${i}] type=${type}[1]  text=${text}[1]  data-testid=${tid}[1]    console=True
    END

Fill Login Form
    [Arguments]    ${username}    ${password}
    [Documentation]    Try common login field strategies in order until one succeeds.
    ${filled}=    Set Variable    ${FALSE}
    FOR    ${user_sel}    ${pass_sel}    IN
    ...    input[type='email']            input[type='password']
    ...    input[name='username']         input[name='password']
    ...    input[name='email']            input[name='password']
    ...    input[id='username']           input[id='password']
        ${status}=    Run Keyword And Ignore Error
        ...    Wait For Elements State    ${user_sel}    visible    timeout=3s
        IF    '${status}[0]' == 'PASS'
            Fill Text      ${user_sel}    ${username}
            Fill Secret    ${pass_sel}    $password
            Log    Filled form using: ${user_sel} / ${pass_sel}    console=True
            Click Submit Button
            ${filled}=    Set Variable    ${TRUE}
            BREAK
        END
    END
    IF    not ${filled}
        Log    WARNING: Could not auto-detect login fields.    console=True
        Log    Open reports/01_login_page_before.png to inspect the form.    console=True
        Log    Then run /find-locator to record the correct selectors.    console=True
        Take Screenshot    filename=${REPORTS_DIR}${/}00_login_form_not_found.png    fullPage=True
        Fail    Login form fields not found — see reports/00_login_form_not_found.png
    END

Click Submit Button
    FOR    ${sel}    IN
    ...    button[type='submit']
    ...    button:text("Login")
    ...    button:text("Sign in")
    ...    button:text("เข้าสู่ระบบ")
    ...    input[type='submit']
        ${status}=    Run Keyword And Ignore Error
        ...    Click    ${sel}
        IF    '${status}[0]' == 'PASS'
            Log    Clicked submit: ${sel}    console=True
            Wait For Load State    networkidle    timeout=${PAGE_LOAD_TIMEOUT}
            RETURN
        END
    END
    Fail    Submit button not found — check reports/01_login_page_before.png

Discover Nav Links
    [Documentation]    Print navigation links visible after login.
    Log    --- NAV LINKS (post-login) ---    console=True
    ${links}=    Get Elements    css=nav a, aside a, [role='navigation'] a
    FOR    ${i}    ${link}    IN ENUMERATE    @{links}
        ${text}=    Run Keyword And Ignore Error    Get Text        ${link}
        ${href}=    Run Keyword And Ignore Error    Get Attribute   ${link}    href
        ${tid}=     Run Keyword And Ignore Error    Get Attribute   ${link}    data-testid
        Log    nav[${i}] text=${text}[1]  href=${href}[1]  data-testid=${tid}[1]    console=True
    END
