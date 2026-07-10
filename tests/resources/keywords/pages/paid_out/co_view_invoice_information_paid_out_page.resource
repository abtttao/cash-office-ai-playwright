*** Settings ***
Library    Browser
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
Click approve button
    Click element when ready    ${co_view_invoice_information_paid_out_locator.btn_approve}
    Wait For Elements State
    ...    ${co_view_invoice_information_paid_out_locator.popup_invoice.lbl_invoice_approved}
    ...    attached    timeout=${PAGE_LOAD_TIMEOUT}

Verify approved popup is visible
    Wait For Elements State
    ...    ${co_view_invoice_information_paid_out_locator.popup_invoice.lbl_invoice_approved}
    ...    visible    timeout=${PAGE_LOAD_TIMEOUT}
