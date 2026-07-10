*** Settings ***
# Central import hub for Paid Out feature — mirrors old project's import.robot pattern.
# Suite files import this resource to get all keywords, variables, and locators in scope.

Library    Browser
Library    String
Library    Collections
Library    BuiltIn

# Shared utilities
Resource   ../keywords/common/cpwebcommon.resource

# Navigation
Resource   ../keywords/navigation/co_nav_page.resource
Resource   ../keywords/navigation/co_choose_bu_page.resource

# Page-level keywords
Resource   ../keywords/pages/paid_out/co_create_invoice_paid_out_page.resource
Resource   ../keywords/pages/paid_out/co_pending_invoice_paid_out_page.resource
Resource   ../keywords/pages/paid_out/co_manage_invoice_paid_out_page.resource
Resource   ../keywords/pages/paid_out/co_view_invoice_information_paid_out_page.resource

# Feature-level keywords
Resource   ../keywords/features/paid_out/co_create_invoice_paid_out_feature.resource
Resource   ../keywords/features/paid_out/co_manage_invoice_paid_out_feature.resource
Resource   ../keywords/features/paid_out/co_pending_invoice_paid_out_feature.resource

# Common variables (BASE_URL, PAGE_LOAD_TIMEOUT, BROWSER, etc.)
Variables  ../variables/common_variables.yaml

# Paid Out locators
Variables  ../locators/paid_out/co_nav_locators.yaml
Variables  ../locators/paid_out/co_choose_bu_locators.yaml
Variables  ../locators/paid_out/co_create_invoice_paid_out_locators.yaml
Variables  ../locators/paid_out/co_pending_invoice_paid_out_locators.yaml
Variables  ../locators/paid_out/co_manage_invoice_paid_out_locators.yaml
Variables  ../locators/paid_out/co_view_invoice_information_paid_out_locators.yaml

# Login locators (needed for nav portal verification)
Variables  ../locators/login_locators.yaml
