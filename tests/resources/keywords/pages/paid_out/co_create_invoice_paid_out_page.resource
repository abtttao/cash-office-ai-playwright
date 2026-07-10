*** Settings ***
Library    Browser
Library    String
Resource   ../../common/cpwebcommon.resource


*** Keywords ***
# --- Invoice number generation ---

Generate invoice number prefix code
    [Arguments]    ${invoice_value}
    ${rand1}=    Evaluate    random.randint(1000, 9999)    random
    ${rand2}=    Evaluate    random.randint(1000, 9999)    random
    ${prefix}=   Convert To String    ${rand1}${rand2}
    ${invoice_value.invoice_info.invoice_number.prefix_code}=
    ...    Replace String    ${invoice_value.invoice_info.invoice_number.prefix_code}    ***replace***    ${prefix}

Generate invoice number subfix code
    [Arguments]    ${invoice_value}
    ${rand}=    Evaluate    random.randint(10000, 99999)    random
    ${subfix}=  Convert To String    ${rand}
    ${invoice_value.invoice_info.invoice_number.subfix_code}=
    ...    Replace String    ${invoice_value.invoice_info.invoice_number.subfix_code}    ***replace***    ${subfix}

Generate invoice number code
    [Arguments]    ${invoice_value}
    ${code}=    Convert To String
    ...    ${invoice_value.invoice_info.invoice_number.prefix_code}/${invoice_value.invoice_info.invoice_number.subfix_code}
    ${invoice_value.invoice_info.invoice_number.code}=
    ...    Replace String    ${invoice_value.invoice_info.invoice_number.code}    ***replace***    ${code}

Get invoice group and update to test data
    [Arguments]    ${invoice_value}
    # Bug B2 fixed: use co_create_invoice_paid_out_locator (NOT paid_in locator)
    ${text}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_invoice_group}
    ${invoice_value.invoice_info.invoice_group}=
    ...    Replace String    ${invoice_value.invoice_info.invoice_group}    ***replace***    ${text}

# --- Page-level verifications ---

Verify create invoice page visible
    Wait Until Element Is Visible
    ...    ${co_create_invoice_paid_out_locator.invoice_header.lbl_invoice}
    ...    timeout=${PAGE_LOAD_TIMEOUT}

Verify voucher number
    [Arguments]    ${invoice_value}
    Wait Until Element Is Visible
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_voucher_number}
    ...    timeout=${PAGE_LOAD_TIMEOUT}
    ${voucher}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_voucher_number}
    ${invoice_value.invoice_info.voucher_number}=
    ...    Replace String    ${invoice_value.invoice_info.voucher_number}    ***replace***    ${voucher}

Verify popup invoice has been created is visible
    Wait Until Element Is Visible
    ...    ${co_create_invoice_paid_out_locator.popup_create_success.lbl_invoice_created}
    ...    timeout=${PAGE_LOAD_TIMEOUT}

Verify popup invoice no approval is visible
    Wait Until Element Is Visible
    ...    ${co_create_invoice_paid_out_locator.popup_create_success.lbl_no_approval}
    ...    timeout=${PAGE_LOAD_TIMEOUT}

# --- Amount verifications (Bug B2 fixed: use paid_out locator) ---

Verify total paid amount
    [Arguments]    ${info_value}
    ${expected}=    Convert To String    ${info_value}
    ${actual}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_paid_amount}
    Should Match    ${actual}    ${expected}

Verify total base amount
    [Arguments]    ${info_value}
    ${expected}=    Convert To String    ${info_value}
    ${actual}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_base_amount}
    Should Match    ${actual}    ${expected}

Verify total vat amount
    [Arguments]    ${info_value}
    ${expected}=    Convert To String    ${info_value}
    ${actual}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_vat_amount}
    Should Match    ${actual}    ${expected}

Verify total include vat amount
    [Arguments]    ${info_value}
    ${expected}=    Convert To String    ${info_value}
    ${actual}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_amount_included_vat}
    Should Match    ${actual}    ${expected}

Verify total wht amount
    [Arguments]    ${info_value}
    ${expected}=    Convert To String    ${info_value}
    ${actual}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_wht}
    Should Match    ${actual}    ${expected}

Verify total invoice amount
    [Arguments]    ${info_value}
    # Bug B6 fixed: was commented out in original — uncommented
    ${expected}=    Convert To String    ${info_value}
    ${actual}=    Get value from element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_invoice_amount}
    Should Match    ${actual}    ${expected}

# --- Header data entry ---

Click action button
    [Arguments]    ${label_name}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.btn_action}    ${label_name}

Click ok in success pop up
    Click element when ready    ${co_create_invoice_paid_out_locator.popup_create_success.btn_ok}

Click attachment file
    [Arguments]    ${attachment_file_name}    ${file_path_vat}    ${file_path_wht}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.attachment.btn_attachment}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.attachment.btn_attachment_vat}
    Upload File By Selector    ${co_create_invoice_paid_out_locator.invoice_header.attachment.txt_attachment}    ${file_path_vat}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${attachment_file_name}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_attachment_title}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.attachment.btn_save}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.attachment.btn_attachment_wht}
    Upload File By Selector    ${co_create_invoice_paid_out_locator.invoice_header.attachment.txt_attachment}    ${file_path_wht}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${attachment_file_name}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_attachment_title}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.attachment.btn_save}
    Click element when ready    ${co_create_invoice_paid_out_locator.invoice_header.attachment.btn_close}

Enter supplier site in invoice header
    [Arguments]    ${info_value}
    Wait Until Keyword Succeeds    ${RETRY_COUNT}    ${RETRY_INTERVAL}
    ...    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${info_value}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_supplier_site}
    Keyboard Key    press    Enter

Enter tax th location in invoice header
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${info_value}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_th_tax_location}
    Keyboard Key    press    Enter

Enter invoice group in invoice header
    [Arguments]    ${info_value}
    Wait Until Keyword Succeeds    ${RETRY_COUNT}    ${RETRY_INTERVAL}
    ...    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${info_value}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_invoice_group}
    Keyboard Key    press    Enter

Enter invoice number in invoice header
    [Arguments]    ${invoice_number}
    Wait Until Keyword Succeeds    ${RETRY_COUNT}    ${RETRY_INTERVAL}
    ...    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.invoice_number.txt_prefix_code}
    ...    ${invoice_number.prefix_code}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.invoice_number.txt_subfix_code}
    ...    ${invoice_number.subfix_code}
    Keyboard Key    press    Enter

Enter invoice type in invoice header
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${info_value}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_invoice_type}
    Keyboard Key    press    Enter

Enter invoice description in invoice header
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${info_value}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_invoice_description}
    Keyboard Key    press    Enter

Enter total paid amount in invoice header
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.invoice_header.txt_information}
    ...    ${info_value}
    ...    ${co_create_invoice_paid_out_label.invoice_header.lbl_total_paid_amount}

# --- Lines ---

Click add line item
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_add_item_line}

Enter data in lines
    [Arguments]    ${column_index}    ${info_value}    ${row_index}
    # Two-step replace: ****replace**** = row, ***replace*** = column
    ${locator}=    Replace String    ${co_create_invoice_paid_out_locator.lines.txt_line}    ****replace****    ${row_index}
    Clear text by press key    ${locator}    ${column_index}
    Input text to element when ready    ${locator}    ${info_value}    ${column_index}

Check vat checkbox
    [Arguments]    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.check_vat}    ${row_index}

Select vat code
    [Arguments]    ${vat_code}    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_vat_select}    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_vat_code}    ${vat_code}

Select wht type
    [Arguments]    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_type_select}    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_wht_type}

Check wht checkbox
    [Arguments]    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.check_wht}    ${row_index}

Select wht code
    [Arguments]    ${wht_code}    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_wht_select}    ${row_index}
    Click element when ready    ${co_create_invoice_paid_out_locator.lines.btn_wht_code}    ${wht_code}

Enter wht distribution combination
    [Arguments]    ${info_value}    ${row_index}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.lines.txt_wht_distribution}
    ...    ${info_value}
    ...    ${row_index}

# --- VAT/WHT Supplier Information ---

Enter seller name in supplier information
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.vat_wht_supplier_information.txt_sellername}
    ...    ${info_value}

Enter seller address in supplier information
    [Arguments]    ${info_value}
    Clear text by press key    ${co_create_invoice_paid_out_locator.vat_wht_supplier_information.txt_selleraddress}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.vat_wht_supplier_information.txt_selleraddress}
    ...    ${info_value}

Enter seller tax id in supplier information
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.vat_wht_supplier_information.txt_sellertaxnumber}
    ...    ${info_value}

Enter seller tax branch in supplier information
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.vat_wht_supplier_information.txt_sellertaxbranch}
    ...    ${info_value}

Select withholding tax condition
    [Arguments]    ${info_value}
    Click element when ready    ${co_create_invoice_paid_out_locator.wht_information.btn_withholding_condition}
    Click element when ready    ${co_create_invoice_paid_out_locator.wht_information.btn_withholding_option}    ${info_value}

# --- VAT Information ---

Enter tax invoice number in vat information
    [Arguments]    ${info_value}
    Input text to element when ready
    ...    ${co_create_invoice_paid_out_locator.vat_information.txt_vat_invoice_number}
    ...    ${info_value}
