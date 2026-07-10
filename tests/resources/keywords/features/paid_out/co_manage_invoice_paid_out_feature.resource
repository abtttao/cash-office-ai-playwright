*** Settings ***
Library    Browser
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
Search and view invoice
    [Arguments]    ${test_data}
    Click business unit for search invoice
    Click to choose business unit options for search invoice    ${test_data.invoice_info.business_unit}
    Enter data for search invoice
    ...    ${test_data.invoice_info.invoice_number.code}
    ...    ${co_manage_invoice_label.lbl_invoice_number}
    Enter data for search invoice
    ...    ${test_data.invoice_info.invoice_group}
    ...    ${co_manage_invoice_label.lbl_invoice_group}
    Click to search information
    Click select invoice line
    Click to view information
