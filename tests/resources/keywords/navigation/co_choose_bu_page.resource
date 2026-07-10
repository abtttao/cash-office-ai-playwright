*** Settings ***
Library    Browser
Library    String
Resource   ../common/cpwebcommon.resource


*** Keywords ***
Click choose bu type ${bu_type}
    # Navigates BU selection page — locator needs /find-locator verification
    ${locator}=    Replace String    ${co_choose_bu_locator.btn_bu_type}    ***replace***    ${bu_type}
    Click element when ready    ${locator}
