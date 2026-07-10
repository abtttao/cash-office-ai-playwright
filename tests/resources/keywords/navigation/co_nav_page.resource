*** Settings ***
Library    Browser
Library    String
Resource   ../common/cpwebcommon.resource


*** Keywords ***
Click paid out
    Click element when ready    ${co_nav_locator.lbl_paid_out}

Click paid out menu ${menu_label}
    ${locator}=    Replace String    ${co_nav_locator.lbl_paid_out_menu}    ***replace***    ${menu_label}
    Click element when ready    ${locator}

Click master data
    Click element when ready    ${co_nav_locator.lbl_master_data}

Click master data menu ${menu_label}
    ${locator}=    Replace String    ${co_nav_locator.lbl_master_data_menu}    ***replace***    ${menu_label}
    Click element when ready    ${locator}

Verify portal page visible
    Wait For Elements State    ${POST_LOGIN_INDICATOR}    attached    timeout=${PAGE_LOAD_TIMEOUT}
