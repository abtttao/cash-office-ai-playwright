*** Settings ***
Library    Browser
Library    String
Library    Collections
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
Enter header information to create invoice
    [Arguments]    ${test_data}    ${attachment_path}
    Verify create invoice page visible
    Enter supplier site in invoice header        ${test_data.invoice_info.supplier_site}
    Enter tax th location in invoice header      ${test_data.invoice_info.th_tax_location}
    Enter invoice group in invoice header        ${test_data.invoice_info.invoice_group}
    Generate invoice number prefix code          ${test_data}
    Generate invoice number subfix code          ${test_data}
    Generate invoice number code                 ${test_data}
    Enter invoice number in invoice header       ${test_data.invoice_info.invoice_number}
    Enter invoice type in invoice header         ${test_data.invoice_info.invoice_type}
    Enter invoice description in invoice header  ${test_data.invoice_info.invoice_description}
    Enter total paid amount in invoice header     ${test_data.invoice_info.total_paid_amount}
    Get invoice group and update to test data    ${test_data}
    IF    '${attachment_path}' != 'None'
        Click attachment file
        ...    ${test_data.invoice_info.attachment.file_name}
        ...    ${attachment_path.file_path_vat}
        ...    ${attachment_path.file_path_wht}
    END

Enter data in lines to create invoice
    [Arguments]    ${test_data}
    [Documentation]    Enters all line items from test_data.lines.
    ...    Returns a dict: paid_amount, base_amount, vat_amount, include_vat_amount, wht_amount, total_invoice_amount.
    ${total_base}=    Set Variable    ${0}
    ${total_vat}=     Set Variable    ${0}
    ${total_wht}=     Set Variable    ${0}
    ${row}=           Set Variable    ${1}
    FOR    ${line}    IN    @{test_data.lines}
        Click add line item
        Enter data in lines
        ...    ${co_create_invoice_paid_out_locator.lines.table_line.type}
        ...    ${line.line_type}
        ...    ${row}
        Enter data in lines
        ...    ${co_create_invoice_paid_out_locator.lines.table_line.distribution_combination}
        ...    ${line.distribution_combination}
        ...    ${row}
        Enter data in lines
        ...    ${co_create_invoice_paid_out_locator.lines.table_line.description}
        ...    ${line.description}
        ...    ${row}
        Enter data in lines
        ...    ${co_create_invoice_paid_out_locator.lines.table_line.amount}
        ...    ${line.amount}
        ...    ${row}
        IF    '${line.has_vat}' == 'True'
            Check vat checkbox    ${row}
            Select vat code    ${line.vat_code}    ${row}
            ${line_vat}=    Evaluate    round(float(${line.amount}) * 0.07, 2)
            ${total_vat}=   Evaluate    round(${total_vat} + ${line_vat}, 2)
        END
        IF    '${line.has_wht}' == 'True'
            Select wht type    ${row}
            Check wht checkbox    ${row}
            Select wht code    ${line.wht_code}    ${row}
            Enter wht distribution combination    ${line.wht_distribution}    ${row}
        END
        ${total_base}=    Evaluate    round(${total_base} + float(${line.amount}), 2)
        ${row}=           Evaluate    ${row} + 1
    END
    ${include_vat}=        Evaluate    round(${total_base} + ${total_vat}, 2)
    ${total_invoice}=      Evaluate    round(${include_vat} - ${total_wht}, 2)
    ${total_amount_data}=    Create Dictionary
    ...    paid_amount=${test_data.invoice_info.total_paid_amount}
    ...    base_amount=${total_base}
    ...    vat_amount=${total_vat}
    ...    include_vat_amount=${include_vat}
    ...    wht_amount=${total_wht}
    ...    total_invoice_amount=${total_invoice}
    RETURN    ${total_amount_data}

Verify total of paid amount, base amount, include vat amount, vat and wht amount
    [Arguments]    ${total_amount_data}
    Verify total paid amount        ${total_amount_data.paid_amount}
    Verify total base amount        ${total_amount_data.base_amount}
    Verify total vat amount         ${total_amount_data.vat_amount}
    Verify total include vat amount ${total_amount_data.include_vat_amount}
    Verify total wht amount         ${total_amount_data.wht_amount}
    Verify total invoice amount     ${total_amount_data.total_invoice_amount}
