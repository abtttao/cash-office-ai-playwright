*** Settings ***
Library    Browser
Library    String
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
# --- Row selection ---

Click select invoice row
    [Arguments]    ${invoice_number}
    Click element when ready    ${co_pending_invoice_locator.invoice_lists.invoice_row}    ${invoice_number}

# --- Action buttons ---

Click view invoice
    Click element when ready    ${co_pending_invoice_locator.buttons.btn_view}
    # Bug B9 fixed: replaced Sleep 3s with element wait
    Wait For Elements State
    ...    ${co_view_invoice_information_paid_out_locator.btn_approve}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}

Click approve invoice
    Click element when ready    ${co_pending_invoice_locator.buttons.btn_approve}
    # Bug B9 fixed: replaced Sleep 3s with popup element wait
    Wait For Elements State
    ...    ${co_pending_invoice_locator.popup_invoice.btn_ok}
    ...    attached    timeout=${PAGE_LOAD_TIMEOUT}

Click reject invoice
    Click element when ready    ${co_pending_invoice_locator.buttons.btn_reject}

Click cancel invoice
    Click element when ready    ${co_pending_invoice_locator.buttons.btn_cancel_invoice}

# --- Approval popup ---

Click ok on popup after approve invoice
    Click element when ready    ${co_pending_invoice_locator.popup_invoice.btn_ok}

Verify approved popup is visible
    Wait For Elements State
    ...    ${co_pending_invoice_locator.popup_invoice.lbl_invoice_approve_next_level}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}

Verify approval successfuly popup is visible
    [Arguments]    ${invoice_number}
    ${locator}=    Replace String
    ...    ${co_pending_invoice_locator.popup_invoice.lbl_invoice_approve_success}
    ...    ***replace***    ${invoice_number}
    Wait For Elements State    ${locator}    visible    timeout=${PAGE_LOAD_TIMEOUT}

Verify lasted approval successfuly popup is visible
    [Arguments]    ${invoice_number}
    ${locator}=    Replace String
    ...    ${co_pending_invoice_locator.popup_invoice.lbl_invoice_lasted_approve_success}
    ...    ***replace***    ${invoice_number}
    Wait For Elements State    ${locator}    visible    timeout=${PAGE_LOAD_TIMEOUT}

# --- Reject popup ---

Click confirm reject
    Click element when ready    ${co_pending_invoice_locator.popup_reject.btn_confirm_reject}

Click select reject reason
    Click element when ready    ${co_pending_invoice_locator.popup_reject.btn_reject_opt}

Select reject reason
    Click element when ready    ${co_pending_invoice_locator.popup_reject.otp_reject_reason}

Enter reject comment
    [Arguments]    ${comment}=Reject by automate test
    Input text to element when ready
    ...    ${co_pending_invoice_locator.popup_reject.txt_reject_comment}
    ...    ${comment}

Click reject on popup
    Click element when ready    ${co_pending_invoice_locator.popup_reject.btn_reject}
    # Bug B9 fixed: replaced Sleep 3s with success label wait
    Wait For Elements State
    ...    ${co_pending_invoice_locator.popup_reject.lbl_reject_success}
    ...    attached    timeout=${PAGE_LOAD_TIMEOUT}

Verify reject success popup is visible
    [Arguments]    ${invoice_number}
    ${locator}=    Replace String
    ...    ${co_pending_invoice_locator.popup_reject.lbl_reject_success}
    ...    ***replace***    ${invoice_number}
    Wait For Elements State    ${locator}    visible    timeout=${PAGE_LOAD_TIMEOUT}

# --- Cancel popup ---

Click cancel on popup
    Click element when ready    ${co_pending_invoice_locator.popup_invoice.btn_cancel}

Click select cancel reason
    Click element when ready    ${co_pending_invoice_locator.popup_invoice.cancel_invoice.btn_cancel_opt}

Select cancel reason
    [Arguments]    ${reason}=เอกสารแนบไม่สมบูรณ์
    Click element when ready
    ...    ${co_pending_invoice_locator.popup_invoice.cancel_invoice.opt_cancel_reason}
    ...    ${reason}

Enter cancel comment
    [Arguments]    ${comment}=Cancel by automate test
    Input text to element when ready
    ...    ${co_pending_invoice_locator.popup_invoice.cancel_invoice.txt_comment}
    ...    ${comment}

Verify popup confirm cancel invoice is visible
    Wait For Elements State
    ...    ${co_pending_invoice_locator.popup_invoice.lbl_invoice_cancel}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}

Verify cancel success popup is visible
    [Arguments]    ${invoice_number}
    ${locator}=    Replace String
    ...    ${co_pending_invoice_locator.popup_invoice.lbl_cancel_success}
    ...    ***replace***    ${invoice_number}
    Wait For Elements State    ${locator}    visible    timeout=${PAGE_LOAD_TIMEOUT}

# --- Negative check ---

Not found invoice
    [Arguments]    ${invoice_number}
    ${locator}=    Replace String
    ...    ${co_pending_invoice_locator.invoice_lists.invoice_row}
    ...    ***replace***    ${invoice_number}
    Wait For Elements State    ${locator}    detached    timeout=${DEFAULT_TIMEOUT}
