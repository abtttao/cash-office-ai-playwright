*** Settings ***
Library    Browser
Library    String
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
Open pending invoice and select row
    [Arguments]    ${invoice_number}
    Click paid out
    Click paid out menu ${co_nav_label.btn_pending_invoice}
    Wait Until Element Is Visible
    ...    ${co_pending_invoice_locator.buttons.btn_search}
    ...    timeout=${PAGE_LOAD_TIMEOUT}
    Click select invoice row    ${invoice_number}

Approve invoice as intermediate approver
    [Arguments]    ${invoice_number}
    Open pending invoice and select row    ${invoice_number}
    Click view invoice
    Click approve button
    Verify approved popup is visible

Approve invoice as final approver
    [Arguments]    ${invoice_number}
    Open pending invoice and select row    ${invoice_number}
    Click approve invoice
    Verify lasted approval successfuly popup is visible    ${invoice_number}

Reject invoice
    [Arguments]    ${invoice_number}    ${comment}=Reject by automate test
    Open pending invoice and select row    ${invoice_number}
    Click reject invoice
    Click confirm reject
    Click select reject reason
    Select reject reason
    Enter reject comment    ${comment}
    Click reject on popup
    Verify reject success popup is visible    ${invoice_number}

Cancel invoice
    [Arguments]    ${invoice_number}    ${reason}=เอกสารแนบไม่สมบูรณ์    ${comment}=Cancel by automate test
    Open pending invoice and select row    ${invoice_number}
    Click cancel invoice
    Verify popup confirm cancel invoice is visible
    Click select cancel reason
    Select cancel reason    ${reason}
    Enter cancel comment    ${comment}
    Click cancel on popup
    Verify cancel success popup is visible    ${invoice_number}
