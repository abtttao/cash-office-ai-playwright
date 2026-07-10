*** Settings ***
Library    Browser
Library    String
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
Click to view information
    Click element when ready    ${co_manage_invoice_locator.search_information.buttons.btn_view}

Click to search information
    Click element when ready    ${co_manage_invoice_locator.search_information.buttons.btn_search}

Click to reset information
    Click element when ready    ${co_manage_invoice_locator.search_information.buttons.btn_reset}

Click business unit for search invoice
    Click element when ready    ${co_manage_invoice_locator.search_information.buttons.btn_business_unit}

Click to choose business unit options for search invoice
    [Arguments]    ${info_value}
    Click element when ready
    ...    ${co_manage_invoice_locator.search_information.buttons.lbl_choose_option}
    ...    ${info_value}

Click select invoice line
    Click element when ready    ${co_manage_invoice_locator.table_infomation.table_line}

Enter data for search invoice
    [Arguments]    ${info_value}    ${label_name}
    Clear text by press key
    ...    ${co_manage_invoice_locator.search_information.txt_information}
    ...    ${label_name}
    Input text to element when ready
    ...    ${co_manage_invoice_locator.search_information.txt_information}
    ...    ${info_value}
    ...    ${label_name}

Verify invoice status is validated
    [Arguments]    ${invoice_number}
    Wait until element is visible except stale
    ...    ${co_manage_invoice_locator.table_infomation.table_line_validate_status}
    ...    ${invoice_number}

Verify invoice status is canceled
    [Arguments]    ${invoice_number}
    Wait until element is visible except stale
    ...    ${co_manage_invoice_locator.table_infomation.table_line_cancel_status}
    ...    ${invoice_number}
